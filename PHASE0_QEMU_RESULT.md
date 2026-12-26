# Phase 0 — QEMU arm64-virt Boot Result

**Verdict: BOOT — kernel prompt / userland reached. Pipeline verified. No hardware risk.**

## Environment

- WSL `Ubuntu-22.04`, `qemu-system-aarch64` 6.2.0 (`qemu-efi-aarch64` / AAVMF 64 MB)
- Boot image: `C:\Users\user\Downloads\LiberNT-img-clang-arm64\LiberNT.img` (4 GiB raw MBR disk, 64 MiB FAT32 EFI partition + 3.9 GiB NTFS system partition)
- Script: `phase0_qemu_boot.sh`
- Captured logs: `phase0_qemu/serial_output.log`, `phase0_qemu/qemu_stdout.log`

## Root cause of the initial failure

`qemu_stdout.log` originally contained:

```text
qemu-system-aarch64: -append only allowed with -kernel option
```

QEMU only accepts `-append` when `-kernel` is supplied. The initial command passed a kernel cmdline without a kernel, and the first script booted AAVMF firmware without any bootable media. The fixed script boots the image **entirely through AAVMF UEFI** (no `-kernel`, no `-append`).

## Verified working command

```bash
WORKDIR=/mnt/d/Documents/LibreDevice/phase0_qemu
cp /usr/share/AAVMF/AAVMF_VARS.fd "$WORKDIR/AAVMF_VARS_work.fd"
qemu-img create -f qcow2 -F raw \
  -b '/mnt/c/Users/user/Downloads/LiberNT-img-clang-arm64/LiberNT.img' \
  "$WORKDIR/boot_overlay.qcow2"

qemu-system-aarch64 -M virt -cpu cortex-a53 -smp 4 -m 2048M -nographic \
  -drive if=pflash,format=raw,file=/usr/share/AAVMF/AAVMF_CODE.fd,readonly=on \
  -drive if=pflash,format=raw,file="$WORKDIR/AAVMF_VARS_work.fd" \
  -device qemu-xhci \
  -device usb-storage,drive=bootimg,removable=on \
  -drive if=none,id=bootimg,format=qcow2,file="$WORKDIR/boot_overlay.qcow2" \
  -boot order=d,menu=on \
  -serial "file:$WORKDIR/serial_output.log" \
  -monitor none -display none
```

Run with `bash phase0_qemu_boot.sh` (optional env overrides: `BOOT_IMAGE`, `AAVMF_CODE`, `AAVMF_VARS_SRC`, `TIMEOUT`, `KERNEL`, `INITRD`, `DTB`, `APPEND`).

The Issue #1 (0.1) CMake profile draft for `LiberNT/media/boot/arm64_boot_media.cmake` is
stored as `patches/libernt-qemu-arm64-virt.patch` (see `patches/README.md`); it was not used
for the verified boot above and has not been pushed to upstream `LiberNT/LiberNT`.

### Why USB storage instead of virtio-blk

The image's BCD stores the ARC boot path `multi(0)disk(0)rdisk(1)partition(2)`.
With `-device virtio-blk-device`, the kernel reached `kdb:>` but crashed with
`Fatal System Error: 0x0000007B` (`I/O: no device answered to the ARC boot name multi(0)disk(0)rdisk(1)partition(2)`).
Attaching the disk via `qemu-xhci` + `usb-storage,removable=on` matches the boot path and boots cleanly.

### Write protection

Test boots use a disposable qcow2 overlay (`phase0_qemu/boot_overlay.qcow2`) over the
read-only-referenced base image, so repeated runs do not modify the original `LiberNT.img`.

## Serial output evidence

From `phase0_qemu/serial_output.log`:

```text
BdsDxe: loading Boot0001 "UEFI QEMU QEMU USB HARDDRIVE 1-0000:00:02.0-1" ...
LiberNT Boot Manager, firmware EDK II revision 0x00010000, UEFI 2.70
BCD store \EFI\LiberNT\Boot\BCD: 2 entries, 0 tools, timeout 3 s
LiberNT OS Loader, firmware EDK II revision 0x00010000, UEFI 2.70
OS loader: handing over, boot device multi(0)disk(0)rdisk(1)partition(2), hal device multi(0)disk(0)rdisk(1)partition(1)
[arm64][GIC] Architecture: GICv2
[arm64] KeStartAllProcessors: Successfully started 3 APs
AUTOCHK: Checking \??\C:
DXGKRNL: DISPLAY_BRIDGE: adapter ... desktop ready 1024x768 (scanout)
DxStartupDxgkInt: Entry
```

The guest continued running until the script's `timeout` terminated QEMU (`exit 124`);
no fatal system error occurred in the USB-storage boot.

### Note on Safe mode

The first three direct-write boot tests incremented the BCD "unfinished starts" counter
in `LiberNT.img` to 3, so subsequent boots enter Safe mode (`SAFEBOOT:MINIMAL`). This is
a boot-manager state in the image, not a pipeline failure; the overlay prevents further
changes to the base image.

## Gate outcome

- **Phase 0 gate (0.2 / 0.3): PASS** — `BOOT`, LiberNT OS Loader and `ntoskrnl.exe` ran and reached userland.
- **Issue #5 (QEMU Profile Validation): PASS** — AAVMF 64 MB firmware used, full boot sequence verified.
- **Next:** proceed to Phase 1 (preloader signature analysis) and Phase 3/4 platform package work.

# QEMU arm64-virt profile for LiberNT (Phase 0)

## 0.1: Add QEMU arm64-virt profile to media/boot/arm64_boot_media.cmake

**File to modify:** `media/boot/arm64_boot_media.cmake`

**Current content structure:**
```cmake
# Existing profiles:
# RPI_SUPPORT, RPI3/4/5_SUPPORT, APPLE_SILICON_SUPPORT, NINTENDO_SWITCH_SUPPORT, etc.

# NEW QEMU arm64-virt profile to add:
QEMU_ARM64_VIRT:
    RPI_SUPPORT: OFF
    RPI3_SUPPORT: OFF
    RPI4_SUPPORT: OFF
    RPI5_SUPPORT: OFF
    APPLE_SILICON_SUPPORT: OFF
    NINTENDO_SWITCH_SUPPORT: OFF
    QEMU_EFI: ON
    QEMU_EFI_FILE: "QEMU_EFI.fd"
    QEMU_EFI_ARGS: "-drive if=pflash,format=raw,file=QEMU_EFI.fd"
    QEMU_KERNEL: "virt"
    QEMU_KERNEL_CMDLINE: "console=ttyAMA0 root=/dev/vda rootwait rootwait"
    QEMU_DTB: "virt.dtb"
    QEMU_DTB_ARGS: "-device virtio-mmio,chardev=virtio-0-0-0-0"
    QEMU_VIRT: ON
    QEMU_VIRT_CPU: "cortex-a53"
    QEMU_VIRT_CPU_COUNT: "4"
    QEMU_VIRT_MEMORY: "2048M"
```

**Action:**
- Add the `QEMU_ARM64_VIRT` profile block to `media/boot/arm64_boot_media.cmake`
- Ensure it follows the same structure as existing profiles (RPI, RPI3/4/5, etc.)
- Verify that the profile enables QEMU_EFI, sets the kernel to `virt`, and specifies `virt.dtb` as the DTB

**Verification:**
- After adding the profile, run `./build.sh --profile QEMU_ARM64_VIRT` or equivalent
- Verify that the profile is recognized and that the build process can proceed to run `qemu-system-aarch64 -M virt -cpu cortex-a53 -smp 4`

**Deliverable:**
- Modified `media/boot/arm64_boot_media.cmake` with the QEMU_ARM64_VIRT profile added
- Verification that the profile is recognized by the build system
- Note: This file must be added to the repo and committed

---

## 0.2: Boot LiberNT arm64 image in qemu-system-aarch64

**Verified command (AAVMF UEFI boot; no `-kernel`/`-append`):**
```bash
WORKDIR=/mnt/d/Documents/LibreDevice/phase0_qemu
cp /usr/share/AAVMF/AAVMF_VARS.fd "$WORKDIR/AAVMF_VARS_work.fd"
qemu-img create -f qcow2 -F raw \
  -b '/mnt/c/Users/user/Downloads/LiberNT-img-clang-arm64/LiberNT.img' \
  "$WORKDIR/boot_overlay.qcow2"

qemu-system-aarch64 -M virt -cpu cortex-a53 -smp 4 -m 2048M -nographic \
  -drive if=pflash,format=raw,file=/usr/share/AAVMF/AAVMF_CODE.fd,readonly=on \
  -drive if=pflash,format=raw,file="$WORKDIR/AAVMF_VARS_work.fd" \
  -device qemu-xhci -device usb-storage,drive=bootimg,removable=on \
  -drive if=none,id=bootimg,format=qcow2,file="$WORKDIR/boot_overlay.qcow2" \
  -boot order=d,menu=on \
  -serial "file:$WORKDIR/serial_output.log" -monitor none -display none
```

Automated runner: `bash phase0_qemu_boot.sh` (see `PHASE0_QEMU_RESULT.md` for full evidence).
Note: do **not** combine `-append` with UEFI pflash boot — `-append` is only valid with
`-kernel` (the original failure was `qemu-system-aarch64: -append only allowed with -kernel option`).
USB storage is required because the image's ARC boot path is
`multi(0)disk(0)rdisk(1)partition(2)`; virtio-blk triggers `0x7B`.

**Result (Dec 27 2026): BOOT — kernel prompt / userland reached.**
Serial log: `phase0_qemu/serial_output.log` (`LiberNT Boot Manager` → `LiberNT OS Loader` →
`ntoskrnl.exe` / GICv2 / `AUTOCHK` / `DXGKRNL` / Win32k, no fatal system error).

---

## 0.3: Report the results

**Actual report:** `BOOT - Kernel prompt reached` ("No hardware risk; pipeline verified").
Full details in `PHASE0_QEMU_RESULT.md`.

**Gate:**
- Phase 0 gate passed; proceed to Phase 1 and later phases.
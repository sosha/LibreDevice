#!/bin/bash
# Phase 0 QEMU boot test — AAVMF (AArch64 UEFI) on QEMU virt machine
# Goal: boot a LiberNT ARM64 image in QEMU virt and capture serial output.
# Result is BOOT/NO_BOOT based on whether the LiberNT OS Loader / kernel runs.
set -euo pipefail
set -x

WORKDIR="${WORKDIR:-/mnt/d/Documents/LibreDevice/phase0_qemu}"
BOOT_IMAGE="${BOOT_IMAGE:-/mnt/c/Users/user/Downloads/LiberNT-img-clang-arm64/LiberNT.img}"
IMAGE_FORMAT="${IMAGE_FORMAT:-raw}"
AAVMF_CODE="${AAVMF_CODE:-/usr/share/AAVMF/AAVMF_CODE.fd}"
AAVMF_VARS_SRC="${AAVMF_VARS_SRC:-/usr/share/AAVMF/AAVMF_VARS.fd}"
KERNEL="${KERNEL:-}"        # Optional: direct kernel (Image/vmlinuz)
INITRD="${INITRD:-}"        # Optional: initrd for direct-kernel boot
DTB="${DTB:-}"              # Optional: DTB for direct-kernel boot
APPEND="${APPEND:-console=ttyAMA0 earlycon=pl011,0x09000000 rootwait}"
TIMEOUT="${TIMEOUT:-90}"

mkdir -p "$WORKDIR"
cd "$WORKDIR"

# Copy VARS to a writable location (QEMU writes UEFI variables to pflash)
cp "$AAVMF_VARS_SRC" ./AAVMF_VARS_work.fd
rm -f ./serial_output.log ./qemu_stdout.log

# Build QEMU command.
# IMPORTANT: do NOT pass -append without -kernel (QEMU rejects that combination).
QEMU_CMD=(
    qemu-system-aarch64
    -M virt
    -cpu cortex-a53
    -smp 4
    -m 2048M
    -nographic
    -drive "if=pflash,format=raw,file=${AAVMF_CODE},readonly=on"
    -drive "if=pflash,format=raw,file=./AAVMF_VARS_work.fd"
    -serial "file:${WORKDIR}/serial_output.log"
    -monitor none
    -display none
)

# Preferred for Phase 0: boot the LiberNT disk image via UEFI (no -kernel/-append).
# Attaching via qemu-xhci + usb-storage matches the ARC boot path baked into the image
# (multi(0)disk(0)rdisk(1)partition(2)); virtio-blk-device gives 0x7B instead.
if [ -n "$KERNEL" ]; then
    if [ ! -f "$KERNEL" ]; then
        echo "ERROR: KERNEL not found: $KERNEL" >&2
        exit 2
    fi
    QEMU_CMD+=(-kernel "$KERNEL" -append "$APPEND")
    if [ -n "$INITRD" ]; then
        [ -f "$INITRD" ] || { echo "ERROR: INITRD not found: $INITRD" >&2; exit 2; }
        QEMU_CMD+=(-initrd "$INITRD")
    fi
    if [ -n "$DTB" ]; then
        [ -f "$DTB" ] || { echo "ERROR: DTB not found: $DTB" >&2; exit 2; }
        QEMU_CMD+=(-dtb "$DTB")
    fi
elif [ -f "$BOOT_IMAGE" ]; then
    # Use a disposable qcow2 overlay so test boots never modify the base image.
    OVERLAY="${WORKDIR}/boot_overlay.qcow2"
    rm -f "$OVERLAY"
    qemu-img create -f qcow2 -F "$IMAGE_FORMAT" -b "$BOOT_IMAGE" "$OVERLAY" >/dev/null
    QEMU_CMD+=(
        -device qemu-xhci
        -device usb-storage,drive=bootimg,removable=on
        -drive "if=none,id=bootimg,format=qcow2,file=${OVERLAY}"
        -boot order=d,menu=on
    )
else
    echo "ERROR: No boot target found." >&2
    echo "Provide one of:" >&2
    echo "  - BOOT_IMAGE=<path to LiberNT arm64 .img/.iso> (UEFI boot)" >&2
    echo "    default: $BOOT_IMAGE" >&2
    echo "  - KERNEL=<path to kernel Image> [INITRD=...] [DTB=...] (direct boot)" >&2
    exit 2
fi

# Boot QEMU, capture serial output. Timeout is expected when the guest stays alive.
set +e
timeout "$TIMEOUT" "${QEMU_CMD[@]}" > "${WORKDIR}/qemu_stdout.log" 2>&1
QEMU_EXIT=$?
set -e

echo "=== QEMU exit code: ${QEMU_EXIT} (124 = timeout with guest still running) ==="
echo "=== QEMU stdout/stderr (tail) ==="
tail -n 40 "${WORKDIR}/qemu_stdout.log" 2>/dev/null || echo "(no qemu log)"
echo "=== Serial output (head) ==="
head -n 40 "${WORKDIR}/serial_output.log" 2>/dev/null || echo "(no serial output)"
echo "=== Serial output (tail) ==="
tail -n 80 "${WORKDIR}/serial_output.log" 2>/dev/null || echo "(no serial output)"

# Phase 0 gate: BOOT if the LiberNT OS loader / kernel reached a usable prompt or userland.
if grep -Eqi "LiberNT OS Loader|ntoskrnl.exe|kdb:>|AUTOCHK|SMSS:|DXGKRNL" "${WORKDIR}/serial_output.log" 2>/dev/null; then
    echo "=== RESULT: BOOT (LiberNT OS Loader and kernel ran) ==="
    if grep -Eq "Fatal System Error|Stop code: 0x0000007B" "${WORKDIR}/serial_output.log" 2>/dev/null; then
        echo "=== WARNING: kernel bugcheck occurred (see serial_output.log) ==="
    fi
    exit 0
fi

echo "=== RESULT: NO_BOOT (no LiberNT boot markers found in serial output) ==="
exit 1

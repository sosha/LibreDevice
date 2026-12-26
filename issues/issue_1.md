# Phase 0: Add QEMU arm64-virt profile to media/boot/arm64_boot_media.cmake

**Goal:** Prove LiberNT's arm64 FDT→ACPI→kernel pipeline boots on a known-good platform before touching MT6795.

**Requirements:**
- 0.1: Add a QEMU-arm64-virt profile to media/boot/arm64_boot_media.cmake, embedding QEMU_EFI.fd + virt.dtb. Follow the structure of the existing RPI profiles listed at `media/boot/*.cmake` (RPI, RPI3/4/5_SUPPORT, APPLE_SILICON_SUPPORT, NINTENDO_SWITCH_SUPPORT).
- 0.2: Boot liberntiso in `qemu-system-aarch64 -M virt -cpu cortex-a53 -smp 4`.
- 0.3: Report: does it reach a kernel prompt? Where does it stop? Capture serial output.
- Gate: If QEMU does not boot to a kernel prompt, stop and report — the pipeline has a defect independent of MT6795.

**Expected deliverables:**
- File modifications/additions to `media/boot/arm64_boot_media.cmake` (profile block, build options).
- Serial console output from qemu boot attempt.
- Verdict: BOOT / NO_BOOT with stopping point.

**Status (Dec 27 2026): BOOT (PASS)** — see `PHASE0_QEMU_RESULT.md`, `phase0_qemu_boot.sh`, and `phase0_qemu/serial_output.log`.

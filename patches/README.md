# Patches

## `libernt-qemu-arm64-virt.patch`

Adds the `QEMU_ARM64_VIRT_SUPPORT` option and QEMU arm64-virt profile variables to
`media/boot/arm64_boot_media.cmake` in [LiberNT/LiberNT](https://github.com/LiberNT/LiberNT)
(Issue #1, requirement 0.1). Generated from the local LiberNT clone at commit `8f717511`
of `media/boot/arm64_boot_media.cmake` (Dec 27 2026).

Apply from the root of a LiberNT clone:

```bash
git apply /path/to/LibreDevice/patches/libernt-qemu-arm64-virt.patch
```

**Status / caveats:**
- This is the CMake profile draft for requirement 0.1. It is intentionally kept as a patch
  rather than pushed to upstream `LiberNT/LiberNT`.
- The verified Phase 0 boot (`BOOT`, see `../PHASE0_QEMU_RESULT.md`) did **not** use this
  CMake profile or a LiberNT build of `QEMU_EFI.fd`/`virt.dtb`; it booted the prebuilt
  `LiberNT.img` directly under AAVMF UEFI via `../phase0_qemu_boot.sh` (USB storage + qcow2
  overlay). The profile's `QEMU_KERNEL`, `QEMU_DTB_ARGS` and `QEMU_KERNEL_CMDLINE` values
  are therefore unverified against the LiberNT CMake build system.

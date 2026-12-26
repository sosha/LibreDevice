# GitHub Issues — LibreDevice: MT6795 LiberNT Porting

---

## Issue #1 — Phase 0: Add QEMU arm64-virt profile to media/boot/arm64_boot_media.cmake

**Title:** Add QEMU arm64-virt profile to media/boot/arm64_boot_media.cmake

**Priority:** 1 (highest — no hardware risk; first phase per work plan)

**Goal:** Prove LiberNT's arm64 FDT→ACPI→kernel pipeline boots on a known-good platform before touching MT6795.

**Requirements:**
- 0.1: Add a QEMU-arm64-virt profile to media/boot/arm64_boot_media.cmake, embedding QEMU_EFI.fd + virt.dtb. Follow the structure of the existing RPI profiles listed at `media/boot/*.cmake` (RPI, RPI3/4/5_SUPPORT, APPLE_SILICON_SUPPORT, NINTENDO_SWITCH_SUPPORT).
- 0.2: Boot liberntiso in `qemu-system-aarch64 -M virt -cpu cortex-a53 -smp 4`.
- 0.3: Report: does it reach a kernel prompt? Where does it stop? Capture serial output.
- Gate: If QEMU does not boot to a kernel prompt, stop and report — the pipeline has a defect independent of MT6795.

**Expected deliverables:**
- File modifications/additions to `media/boot/arm64_boot_media.cmake` (profile block, build options) — draft saved as `patches/libernt-qemu-arm64-virt.patch`.
- Serial console output from qemu boot attempt.
- Verdict: BOOT / NO_BOOT with stopping point.

**Status (Dec 27 2026): BOOT (PASS).** AAVMF UEFI boot of the raw `LiberNT.img` via
`qemu-xhci` + `usb-storage,removable=on` reached the LiberNT OS Loader, `ntoskrnl.exe`,
`AUTOCHK`, `DXGKRNL` and Win32k without a fatal error. See `PHASE0_QEMU_RESULT.md`,
`Phase0_QEMU_Plan.md`, `phase0_qemu_boot.sh`, and `phase0_qemu/serial_output.log`.
Do not use `-append` without `-kernel`; virtio-blk gives `0x7B` for this image's ARC path.

---

## Issue #2 — Phase 1: Preloader signature analysis (parallel gate)

**Title:** Parse MT6795 preloader MMM\x03 block and determine BootROM signature verification

**Priority:** 2 (parallel gate; begins after Phase 0 starts)

**Goal:** Determine whether MT6795 BootROM verifies the preloader signature, and whether custom firmware routes are viable.

**Requirements:**
- 1.1: Parse the MMM\x03 block at offset 0x044 (100 bytes) of the preloader (`gionee6795`). Show hex + ASCII dump.
- 1.2: Identify hash magic, ASN.1 DER, or raw digest format.
- 1.3: Determine whether MT6795 BootROM verifies that signature (search MediaTek BSP docs, MT6795 LK source, or community reports at xda/forum).
- Gate: If BootROM verifies and no bypass exists, report that custom preloader/BootShim routes are closed and stop before Phase 3.

**Expected deliverables:**
- Hex+ASCII dump of the MMM\x03 block.
- Verdict: SIGNED_UNSUPPORTED / SIGNED_WITH_BYPASS / UNSIGNED / UNKNOWN.
- If signed: what signature scheme.

---

## Issue #3 — Phase 2: Acquire the phone DTB (user action, blocks hardware bring-up)

**Title:** Request and decompile MT6795 phone DTB from BLU Pure XL

**Priority:** 3 (user-blocked; must not substitute mainline mt6795.dtsi)

**Goal:** Acquire the exact device-tree blob from the physical phone (BLU Pure XL, MT6795 / Helio X10) for platform package development.

**Requirements:**
- 2.1: Ask the user to extract the DTB via one of:
  - `adb shell "cat /sys/firmware/fdt" > fdt.dtb`
  - Extract from boot image with `mtkclient`.
- 2.2: Decompile with `dtc` and confirm:
  - Interrupt-controller compatible and reg tuples (GICD vs GICC).
  - MMC nodes (which is internal eMMC).
  - PSCI node compatible/method.
  - Each /cpus child's enable-method.
  - UART compatible/base.
- Gate: Do NOT substitute mainline `mt6795.dtsi`. Without the phone DTB, C4 stays BLOCKED and hardware bring-up cannot proceed.

**Expected deliverables:**
- DTB file contents (or user-supplied decompiled DTS).
- List of confirmed hardware nodes (GIC, MSDC, PSCI, UART, CPUs).
- Verdict: DTB_ACQUIRED / DTB_UNAVAILABLE.

---

## Issue #4 — Phase 3: Create MT6795 platform package skeleton (main engineering task)

**Title:** Create Platform/MediaTek/MT6795Pkg using Mu-Mediatek/edk2-mtk templates

**Priority:** 3 (begins after Phase 0 confirmed; depends on Issue #3 DTB acquisition)

**Goal:** Create a new MediaTek UEFI package for MT6795 using existing packages as templates.

**Requirements:**
- 3.1: Create `Platform/MediaTek/MT6795Pkg/` with:
  - `MT6795Pkg.dsc`, `MT6795Pkg.dec`, `MT6795Pkg.fdf`
- 3.2: Create `Silicon/MediaTek/MT6795Pkg/` with SoC library stubs (reflecting MT6795 addresses from the phone DTB).
- 3.3: Write `PlatformBuild.py` following **one** pattern:
  - **T1Pkg pattern** (`PlatformAppendDtb`): append raw DTB after gzipped FD, then mkbootimg without `--dtb_offset`.
  - **T1100Pkg pattern** (`mkbootimg --dtb_offset`): use `mkbootimg --dtb_offset 0x14000000 --dtb <dtb>`.
  - State which pattern is chosen and why (based on whether PcdDeviceTreeStore or fixed dtb_offset address is used).
- 3.4: Create a memory map library reflecting MT6795 addresses from the phone DTB (GIC bases, UART base, MSDC registers, PSCI node).
- 3.5: Include a DXE driver skeleton (for Phase 4) that reads the DTB and installs `FDT_TABLE_GUID`.
- Deliverables: Package tree (`MT6795Pkg/`) + build command that produces an FD. Do NOT claim it boots; claim it builds.

**Expected deliverables:**
- Full `MT6795Pkg/` directory structure.
- `PlatformBuild.py` source.
- Build command and result (FD produced).
- Chosen mechanism: `PlatformAppendDtb` or `mkbootimg --dtb_offset`.

---

## Issue #5 — Phase 4: DTB installation DXE driver

**Title:** Write DXE driver that reads DTB and installs FDT_TABLE_GUID

**Priority:** 4 (depends on Phase 3 package build; Issue #3 DTB acquired)

**Goal:** Write the UEFI DXE driver that makes the DTB available to LiberNT consumers (winldr, fdtacpi, kernel).

**Requirements:**
- 4.1: Write a UEFI DXE driver that reads the DTB:
  - **Option A:** From `PcdDeviceTreeStore` (append-to-FD mechanism, T1Pkg/emeraldPkg style).
  - **Option B:** From a fixed `dtb_offset` address (T1100Pkg/rooPkg style, `--dtb_offset`).
  - State which option is chosen for this MT6795 package.
- 4.2: The driver calls `InstallConfigurationTable(&FDT_TABLE_GUID, Dtb)` before `ExitBootServices`.
- 4.3: Verify the `FDT_TABLE_GUID` value from `MdeModulePkg/Include/Guid/KernelFdt.h` (run `git submodule update --init` in `edk2-mtk` first).
- 4.4: State which file installs it and where in the DXE phase it runs relative to `ExitBootServices`.

**Expected deliverables:**
- DXE driver source (`*.c` / `*.inf`).
- `FDT_TABLE_GUID` value (hex).
- File path and DXE phase position.
- Verification: driver compiles and links in the MT6795 package.

---

## Issue #6 — Overall: Phase status table and constraints

**Title:** Phase status table + constraints + next-actions for MT6795 LiberNT porting

**Priority:** 5 (meta-issue; tracks all phases)

**Requirements:**
- 5.1: Maintain a status table for all phases (0-5) with columns: Phase | Gate | Result (PASS/FAIL/BLOCKED) | Next action.
- 5.2: Document all constraints:
  - No `--depth` clones; full git history.
  - No `mt6795.dtsi` substitution for phone DTB (C4 BLOCKED ON USER DTB).
  - Every claim verified against clone before reliance.
  - No timelines in reports.
  - If a phase's gate fails, stop and report rather than continuing.
  - Mark assumptions not backed by file:line as UNVERIFIED.
- 5.3: Record open unknowns: MT6795 BootROM preloader signature verification (Phase 1 gate), phone DTB availability (Phase 2 gate).

**Expected deliverables:**
- Status table markdown with all phase results.
- Full constraints list.
- Next-action summary (what to do after each gate).

---
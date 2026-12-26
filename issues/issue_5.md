# Issue #5 — Phase 4: DTB installation DXE driver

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

# Issue #4 — Phase 3: Create MT6795 platform package skeleton (main engineering task)

**Title:** Create Platform/MediaKet/MT6795Pkg using Mu-Mediatek/edk2-mtk templates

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

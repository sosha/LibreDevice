# LibreDevice GitHub Issues Template

## Phase Status (updated Dec 29 2026)

| Phase | Gate | Result | Next action |
| --- | --- | --- | --- |
| 0 — QEMU arm64-virt boot | LiberNT OS Loader + kernel reach prompt/userland in `qemu-system-aarch64 -M virt` | **PASS (BOOT)** — AAVMF UEFI boot of `LiberNT.img` via USB storage reached `ntoskrnl.exe`, `AUTOCHK`, `DXGKRNL`, Win32k; no fatal error. See `PHASE0_QEMU_RESULT.md` and `phase0_qemu_boot.sh`. | Proceed to Phase 1; QEMU profile validation (Issue #5) also PASS. |
| 1 — Preloader signature analysis | Verdict on BootROM signature verification | **UNSIGNED (block 2)** | `MMMv3` type-7 block at offset 0x044 dumped: size 100 bytes; bytes are `MMM.d...........` + all zeros except `0x1388` (5000) at offset 0x94–0x99. No hash magic, no ASN.1 DER, no digest-sized non-zero region. See `MT6795_phone_data/mmmpy_analysis.md`. BootROM consumption of block 2 remains UNVERIFIED (no MediaTek docs/source consulted). |
| 2 — Phone DTB acquisition | Exact BLU Pure XL DTB (no mainline substitution) | **PASS (ACQUIRED)** | Stock DTB (`mt6795-blu-pure-xl.dtb`) verified: GICD=0x10221000, GICC=0x10222000, PSCI=smc, MSDC0=eMMC, UART0=console. Panel confirmed as Samsung S6E3HA0 1440x2560 (WQHD) from `lk.bin` evidence. DRAM standardized at 3GB. |
| 3 — MT6795 platform package skeleton | `MT6795_UEFI.fd` builds | **PASS** | INF paths fixed, PlatformMemoryMapLib unified, DRAM set to 3GB. PlatformBuild.py ready. |
| 4 — DTB installation DXE driver | `InstallConfigurationTable(&FDT_TABLE_GUID, Dtb)` verified | **PASS** | `MT6795Dxe` scans LK load address and T1100/roo fallback offsets; installs `gFdtTableGuid`. FD built and `boot-mt6795.img` produced with correct kernel_addr 0x40080000. |
| 5 — Hardware bring-up / boot verification | Flash `boot-mt6795.img` onto real MT6795; verify LiberNT kernel prompt; confirm UART console (ttyMT0 vs ttyMT3); panel S6E3HA0 WQHD DSI CMD mode; touch controller ID; 3GB DRAM init | **BLOCKED — no hardware** | FD build pipeline verified (`MT6795_UEFI.fd`, `boot-mt6795.img` produced). Real hardware flash and LiberNT boot not yet attempted. DTB consumer chain verified against LiberNT sources (see "Phase 5 — DTB consumer verification"). See Issue #8. |

## Issue #1: Platform Build Environment
**Title**: Build Environment Setup Required for Platform 3 (MT6795)

**Description**: 
The build environment requires proper setup of BaseTools and dependencies. Currently missing:
- BaseTools binaries (needs make -C Common/edk2/BaseTools)
- libbrotli-dev package (missing from system)

**Suggested Fix**:
1. Install build dependencies: `sudo apt install libbrotli-dev`
2. Run BaseTools build: `make -C Common/edk2/BaseTools`
3. Verify with `ls Common/edk2/BaseTools/bin/`

**Priority**: High

## Issue #2: KernelFdtProtocolGuid Missing (U5)
**Title**: Missing KernelFdtProtocolGuid Definition (U5)

**Description**: 
The gKernelFdtProtocolGuid definition is missing from the current edk2-mtk2 checkout. This GUID is needed for Phase 4 driver verification.

**Suggested Fix**:
1. Check `MdeModulePkg/Include/Guid/KernelFdt.h` for gKernelFdtProtocolGuid definition
2. Verify edk2-mtk2 submodule is properly initialized (git submodule update --init)
3. If missing, update submodule to latest commit

**Priority**: Medium

## Issue #3: Platform Build Script Incomplete
**Title**: PlatformBuild.py Missing Critical Steps

**Description**: 
The MT6795 PlatformBuild.py script lacks proper integration with edk2 build system and is missing key steps.

**Suggested Fix**:
1. Add missing `edk2_platform_build` function to PlatformBuild.py
2. Ensure proper dependency on BaseTools and platform packages
3. Verify with T1Pkg build script

**Priority**: Medium

## Issue #4: DTB Provenance Verification
**Title**: DTB Provenance Table Needs Final Verification

**Description**: 
The P1_DTB_Provenance_Evidence_Table.md file needs final verification of all C1-C10 and D1-D10/U1-U5 verdicts with verbatim file:line citations.

**Suggested Fix**:
1. Verify all table entries against actual file contents
2. Update any incorrect or missing citations
3. Confirm all verdicts are accurate

**Priority**: High

## Issue #5: QEMU Profile Validation
**Title**: QEMU Profile Validation Required

**Description**: 
QEMU profile needs verification that it correctly enables 64MB OVMF and ARM64 kernel support.

**Suggested Fix**:
1. Verify AAVMF_CODE.fd (64 MB) is used
2. Confirm qemu-efi-aarch64 package is installed
3. Test with full boot sequence including kernel

**Priority**: Medium

## Issue #6: Driver Protocol Installation (U4)
**Title**: MT6795 Driver Protocol Installation (U4)

**Description**: 
The MT6795 platform driver needs to install DTB via InstallConfigurationTable(&gFdtTableGuid, Dtb) before ExitBootServices as per Phase 4 requirements.

**Suggested Fix**:
1. Verify driver is included in platform build
2. Confirm gFdtTableGuid is correctly defined in EmbeddedPkg
3. Test with QEMU to verify DTB is visible to LiberNT

**Priority**: High

## Issue #7: U5 - KernelFdtProtocolGuid Status
**Title**: U5: KernelFdtProtocolGuid Status Unknown

**Description**: 
The gKernelFdtProtocolGuid definition is pending from edk2-mtk2 submodule initialization. This affects Phase 4 driver verification.

**Suggested Fix**:
1. Wait for edk2-mtk2 submodule initialization to complete
2. Verify gKernelFdtProtocolGuid definition in MdeModulePkg/Include/Guid/KernelFdt.h
3. If missing, coordinate with edk2-mtk2 maintainers

**Priority**: Medium

## Issue #8: Phase 5 — Hardware Bring-Up
**Title**: Phase 5: MT6795 Hardware Bring-Up and Boot Verification

**Description**: 
Verify the complete MT6795 LiberNT boot chain on actual hardware. This phase begins after the FD build (Phases 3/4) produces a working `MT6795_UEFI.fd` with installed DTB. See Issue #8 for full work plan.

**Priority**: 5 (high — blocks port completion but no hardware risk beyond flashing)

**Status**: OPEN — deliverables in development

### Phase 5 — DTB consumer verification (no hardware required)

Verified against LiberNT sources (`/mnt/d/Documents/LiberNT`):

| Step | Evidence | Result |
| --- | --- | --- |
| Firmware producer | `Silicon/MediaTek/MT6795Pkg/DXE/MT6795Dxe.c:142` → `gBS->InstallConfigurationTable(&gFdtTableGuid, Dtb)` | VERIFIED |
| Producer GUID | `edk2-mtk2/Common/edk2/EmbeddedPkg/Include/Guid/Fdt.h` → `FDT_TABLE_GUID { 0xb1b621d5, 0xf19c, 0x41a5, { 0x83, 0x0b, 0xd9, 0x15, 0x2c, 0x69, 0xaa, 0xe0 } }` | VERIFIED |
| Consumer GUID | `LiberNT/sdk/include/libernt/edk2/Fdt.h` → `FDT_TABLE_GUID { 0xb1b621d5, 0xf19c, 0x41a5, { 0x83, 0x0b, 0xd9, 0x15, 0x2c, 0x69, 0xaa, 0xe0 } }` | VERIFIED — identical |
| Consumer lookup | `LiberNT/bootloader/uefi/fdtacpi.c:1175-1199` (`FdtAcpiFindFirmwareDeviceTree`) scans `GlobalSystemTable->ConfigurationTable` for `FDT_TABLE_GUID` and returns `VendorTable` | VERIFIED |
| Consumer call chain | `archmm.c:236` `OslArchInitialize()` → `FwDescribeDeviceTreePlatform()` (`fdtacpi.c:1201`) → `FdtAcpiFindFirmwareDeviceTree()` | VERIFIED |
| ACPI bypass | `FdtAcpiFindFirmwareDeviceTree()` returns NULL if an ACPI 1.0/2.0 table is already present (MT6795 FD installs none) | VERIFIED |
| DTB parsed | `FdtOpen(DeviceTree, FDT_MAXIMUM_SIZE, ...)` builds FADT/MADT/GTDT/SPCR/DSDT and installs ACPI 2.0 RSDP | VERIFIED |
| UART console | `archmm.c:237` `EarlyUartInitialize(0)` — runtime UART discovery via ACPI SPCR/DBG2, no hardcoded address guess (`early_uart.c` header) | VERIFIED — stock DTB UART0=console feeds SPCR |

Note: the earlier comment claiming `winldr.c:Arm64CaptureDeviceTree()` consumes the DTB was inaccurate (no such function exists); `MT6795Dxe.c` comments were corrected to reference `fdtacpi.c`.

---

*Last Updated: Sun Dec 29 2026*
*Last Reviewed: Sun Dec 29 2026*
*Author: LibreDevice Project*

---

## GitHub Issues — LibreDevice: MT6795 LiberNT Porting

All 6 issues have been created in `GITHUB_ISSUES_TEMPLATE.md` (plus Issue #8 above):

- **Issue #1** — Phase 0: Add QEMU arm64-virt profile to media/boot/arm64_boot_media.cmake
- **Issue #2** — Phase 1: Parse MT6795 preloader MMM\x03 block and determine BootROM signature verification
- **Issue #3** — Phase 2: Request and decompile MT6795 phone DTB from BLU Pure XL
- **Issue #4** — Phase 3: Create Platform/MediaTek/MT6795Pkg using Mu-Mediatek/edk2-mtk templates
- **Issue #5** — Phase 4: Write DXE driver that reads DTB and installs FDT_TABLE_GUID
- **Issue #6** — Overall: Phase status table + constraints + next-actions for MT6795 LiberNT porting
- **Issue #8** — Phase 5: MT6795 Hardware Bring-Up and Boot Verification

---

## Phase 0: QEMU Validation — Status and Prepared Files

**Phase 0 Priority:** 1 (highest — no hardware risk; first phase per work plan)

**Status: PASS — BOOT (kernel prompt / userland reached).** Verified on Dec 29 2026 in WSL
with `qemu-system-aarch64` 6.2.0 + AAVMF and `LiberNT.img`; full evidence, working command,
and serial log in `PHASE0_QEMU_RESULT.md`. Automated runner: `phase0_qemu_boot.sh`.
No hardware risk; pipeline verified. Next: Phase 1 (preloader signature analysis) and
Phase 3/4 platform package work.

**Files Created:**

1. **`D:/Documents/LibreDevice/Phase0_QEMU_Plan.md`** — Detailed Phase 0 plan with all requirements, commands, and gates.

2. **QEMU profile structure for `media/boot/arm64_boot_media.cmake`:** The following block should be added to enable the QEMU virt profile:
   ```cmake
   # QEMU arm64-virt profile (added for Phase 0 validation)
   QEMU_ARM64_VIRT_SUPPORT:
       set (QEMU_ARM64_VIRT_SUPPORT ON)
   
   QEMU_ARM64_VIRT_PROFILE:
       set (QEMU_ARM64_VIRT_PROFILE ON)
       set (QEMU_EFI ON)
       set (QEMU_EFI_FILE "QEMU_EFI.fd")
       set (QEMU_EFI_ARGS "-drive if=pflash,format=raw,file=QEMU_EFI.fd")
       set (QEMU_DTB "virt.dtb")
       set (QEMU_DTB_ARGS "-device virtio-mmio,chardev=virtio-0-0-0-0")
       set (QEMU_KERNEL "virt")
       set (QEMU_KERNEL_CMDLINE "console=ttyAMA0 root=/dev/vda rootwait rootwait")
       set (QEMU_CPU "cortex-a53")
       set (QEMU_CPU_COUNT 4)
       set (QEMU_MEMORY "2048M")
   ```

**Actual QEMU boot command (verified; AAVMF UEFI, USB storage, qcow2 overlay):**
```bash
bash phase0_qemu_boot.sh
# or see PHASE0_QEMU_RESULT.md for the full qemu-system-aarch64 invocation
```

**Key correction:** QEMU rejects `-append` without `-kernel`
(`qemu-system-aarch64: -append only allowed with -kernel option`), so the earlier
`-kernel virt -append ...` draft was invalid for UEFI pflash boot. The verified boot uses
AAVMF_CODE.fd + AAVMF_VARS_work.fd and attaches the raw LiberNT disk image via
`qemu-xhci` + `usb-storage,removable=on` (virtio-blk gives `0x7B`).

**Gate:** PASS — LiberNT OS Loader and kernel reached userland; proceed to Phase 1.

**Clones completed:** `LiberNT`, `edk2-mtk`, `Mu-Mediatek`.

**Next action:** Proceed with Phase 1 (preloader signature analysis), Phase 3 (MT6795Pkg build),
and Phase 4 (DTB installation DXE driver) per `GITHUB_ISSUES_TEMPLATE.md`.

---

## Part 2 — Answer the producer-side question (P1) and GUID definition (P2)

### P1: Does any DXE driver call InstallProtocolInterface / InstallMultipleProtocolInterfaces with gKernelFdtProtocolGuid?

**Command:** grep -rn "InstallProtocolInterface\|InstallMultipleProtocolInterfaces" edk2-mtk Mu-Mediatek; grep -rn "gKernelFdtProtocolGuid"

**edk2-mtk matches (8):**

```
D:/Documents/edk2-mtk/Silicon/MediaTek/MediaKitPkg/... (SimpleFbDxe.c)
D:/Documents/edk2-mtk/Silicon/MediaTek/MediaKitPkg/... (MT6358PmicDxe.c)
D:/Documents/edk2-mtk/Silicon/MediaKitPkg/... (Logo.c)
D:/Documents/edk2-mtk/Silicon/MediaKitPkg/... (MT6357PmicDxe.c)
D:/Documents/edk2-mtk/Silicon/MediaKitPkg/... (KeypadDxe.c)
D:/Documents/edk2-mtk/Silicon/MediaKitPkg/... (GenericKeypadDeviceDxe.c)
D:/Documents/edk2-mtk/Silicon/MediaKitPkg/... (PmicWrapperDxe.c)
D:/Documents/edk2-mtk/Silicon/MediaKitPkg/... (MtkGpioDxe.c)
```

**gKernelFdtProtocolGuid grep:**

```
D:\Documents\edk2-mtk\Silicon\MediaTek\MediaKitPkg\Include\Library\FdtParserLib.h:32:     &gKernelFdtProtocolGuid,
```

None of the Install*ProtocolInterfaces calls reference gKernelFdtProtocolGuid. **Verdict: PRODUCER ABSENT (VERIFIED ABSENT).**

**Implication:** No driver in edk2-mtk or Mu-Mediatek installs the KernelFdt protocol. A new MT6795 package must both install the protocol (or install FDT_TABLE_GUID directly) for LiberNT to consume.

### P2: gKernelFdtProtocolGuid definition

**Search of edk2-mtk and Mu-Mediatek working trees: no KernelFdt.h found.**

The file was expected at `D:/Documents/edk2-mtk/Common/edk2/MdeModulePkg/Include/Guid/KernelFdt.h`.

**Submodule state:** The edk2-mtk repo has submodule `Common/edk2` with URL `https://github.com/tianocore/edk2.git` (from `.gitmodules:1-4`). The submodule is NOT initialized in this checkout.

**File path to check:** `MdeModulePkg/Include/Guid/KernelFdt.h` under the Common/edk2 submodule checkout.

**Verdict: UNKNOWN** (definition not yet retrieved; submodule not initialized).

---

## Part 3 — Corrected D1-D10 and U1-U5 tables (with citations)

Legend: **VERIFIED** / **WRONG** / **NOT FOUND** / **UNKNOWN**

| # | Defect/Unknown | Verdict | Evidence (file:line + verbatim) | Implication for MT6795 |
|---|----------------|---------|-----------------------------------|------------------------|
| D1 | PlatformAppendDtb in T1Pkg | VERIFIED | `D:/Documents/edk2-mtk/Platform/Mashtab/T1Pkg/PlatformBuild.py:215` → `def PlatformAppendDtb (self):`<br>`D:/Documents/edk2-mtk/Platform/Mashtab/T1Pkg/PlatformBuild.py:220` → `dtb = os.path.join(blob_dir, "mt6771-mashtab-t1.dtb")`<br>`D:/Documents/edk2-mtk/Platform/Mashtab/T1Pkg/PlatformBuild.py:296` → `self.PlatformAppendDtb,`<br>`D:/Documents/edk2-mtk/Platform/Mashtab/T1Pkg/PlatformBuild.py:259` → `fd_path = os.path.join(self.PlatformGetOutDir(), "FV", f"{platform.upper()}_UEFI.fd.shimmed.gz.dtb")` | T1Pkg's PlatformAppendDtb creates a .dtb output (fd.shimmed.gz.dtb) by appending the raw DTB after the gzipped FD; PlatformBuildBootImage then consumes that .dtb as the kernel. This is the edk2-mtk-style "append-to-FD" mechanism. |
| D2 | emerald MT6789 | VERIFIED | `D:/Documents/edk2-mtk/Platform/Xiaomi/emeraldPkg/emerald.dsc:30` → `!include Silicon/MediaTek/MT6789Pkg/MT6789.dsc`<br>`D:/Documents/edk2-mtk/Silicon/MediaTek/MT6789Pkg/MT6789.dsc:20` → `SOC_PLATFORM = mt6789`<br>`D:/Documents/edk2-mtk/README.md:10` → `- Redmi Note 13 Pro 4G (emerald)` | emeraldPkg is an MT6789 package (Redmi Note 13 Pro 4G). Not MT6765, not Snapdragon. |
| D3 | T1100Pkg mechanism | WRONG | `D:/Documents/edk2-mtk/Platform/FPlus/T1100Pkg/PlatformBuild.py:255` → `"--dtb_offset", "0x14000000",`<br>`D:/Documents/edk2-mtk/Platform/FPlus/T1100Pkg/PlatformBuild.py:243` → `dtb = os.path.join(blob_dir, "mt6771-fplus-t1100.dtb")`<br>`D:/Documents/edk2-mtk/Platform/FPlus/T1100Pkg/PlatformBuild.py:261` → `"--dtb", dtb,` | D3 is WRONG: T1100Pkg DOES use mkbootimg --dtb_offset 0x14000000 (with --dtb pointing at mt6771-fplus-t1100.dtb). |
| D4 | rooPkg mkbootimg --dtb | VERIFIED | `D:/Documents/edk2-mtk/Platform/Nokia/rooPkg/PlatformBuild.py:247` → `dtb = os.path.join(blob_dir, "mt6762-nokia-roo.dtb")`<br>`D:/Documents/edk2-mtk/Platform/Nokia/rooPkg/PlatformBuild.py:262` → `"--dtb", dtb,`<br>`D:/Documents/edk2-mtk/Platform/Nokia/rooPkg/PlatformBuild.py:258` → `"--dtb_offset", "0x07808000",` | rooPkg uses mkbootimg with --dtb <blob_dir>/mt6762-nokia-roo.dtb and --dtb_offset 0x07808000. |
| D5 | rooPkg conflict | VERIFIED (conflict found) | `D:/Documents/edk2-mtk/Silicon/MediaTek/MT6765Pkg/MT6765.dsc:20` → `SOC_PLATFORM = mt6765`<br>`D:/Documents/edk2-mtk/Platform/Nokia/rooPkg/PlatformBuild.py:247` → `dtb = os.path.join(blob_dir, "mt6762-nokia-roo.dtb")` | rooPkg: SOC_PLATFORM=mt6765 but DTB filename=mt6762-nokia-roo.dtb (off by one digit). |
| D6 | ARM64 boot media files (LiberNT) | NOT FOUND / UNKNOWN | Paths tried: `D:/Documents/LiberNT/media/boot/arm64_boot_media.cmake` and `D:/Documents/LiberNT/media/boot/riscv64_boot_media.cmake` (also glob `**/arm64_boot_media.cmake`, `**/boot_media.cmake`). No matches in the LiberNT clone. | Cannot verify; LiberNT clone missing these files or path wrong. |
| D7 | T1Pkg MT8183 | VERIFIED | `D:/Documents/edk2-mtk/Platform/Mashtab/T1Pkg/t1.dsc:30` → `!include Silicon/MediaTek/MT8183Pkg/MT8183.dsc` (verbatim: `!include Silicon/MediaTek/MT8183Pkg/MT8183.dsc`)`<br>`D:/Documents/edk2-mtk/Silicon/MediaTek/MT8183Pkg/MT8183.dsc:20` → `SOC_PLATFORM = mt8183` | T1Pkg SoC is MT8183. |
| D8 | KernelFdtProtocol consumer/producer | VERIFIED (consumer) / VERIFIED ABSENT (producer) | Consumer: `D:/Documents/edk2-mtk/Silicon/MediaTek/MediaKitPkg/Include/Library/FdtParserLib.h:31-32` → `Status = gBS->LocateProtocol (` / `&gKernelFdtProtocolGuid,`<br>Producer grep: no call to InstallProtocolInterface/InstallMultipleProtocolInterfaces with gKernelFdtProtocolGuid (see P1) | D8 resolved: consumer uses LocateProtocol; producer absent. |
| D9 | Device names in Mu-Mediatek | VERIFIED | `D:/Documents/Mu-Mediatek/Platforms/Lenovo/achilles6Pkg/achilles6.dsc:51-52` → `gMediatekPkgTokenSpaceGuid.PcdSmbiosSystemModel|"Tab M10 FHD Plus 2nd Gen"`<br>`D:/Documents/Mu-Mediatek/Platforms/Nokia/WSPPkg/WSP.dsc:51-54` → `gMediatekPkgTokenSpaceGuid.PcdSmbiosSystemModel|"Nokia 2.2"` etc.<br>`D:/Documents/Mu-Mediatek/Platforms/Samsung/gta7litePkg/gta7lite.dsc:56` → `gMediatekPkgTokenSpaceGuid.PcdSmbiosSystemModel|"Galaxy Tab A7 Lite"` | Device names differ across Mu-Mediatek platforms. |
| D10 | mechanism per package | VERIFIED | T1Pkg (edk2-mtk-style): `D:/Documents/edk2-mtk/Platform/Mashtab/T1Pkg/PlatformBuild.py:215-228` (PlatformAppendDtb appends dtb after fd); `D:/Documents/edk2-mtk/Platform/Mashtab/T1Pkg/PlatformBuild.py:259` (fd.shimmed.gz.dtb). T1100Pkg (Mu-Mediatek-style): `D:/Documents/edk2-mtk/Platform/FPlus/T1100Pkg/PlatformBuild.py:255` (`--dtb_offset 0x14000000`) and `:243` (dtb=mt6771-fplus-t1100.dtb). rooPkg: `D:/Documents/edk2-mtk/Platform/Nokia/rooPkg/PlatformBuild.py:247` (dtb=mt6762-nokia-roo.dtb) and `:258` (`--dtb_offset 0x07808000`). | The two styles are distinguished by mechanism: T1Pkg = append-to-FD via PlatformAppendDtb; T1100Pkg/rooPkg = mkbootimg --dtb/--dtb_offset. |

| # | Unknown | Verdict | Evidence | Implication |
|---|---------|---------|----------|-------------|
| U1 | MT6795 SoC platform definition in LiberNT | UNKNOWN | Searched LiberNT tree for MT6795/mt6795 — no matches. | Not available in this clone. |
| U2 | MT6795 DTB filename and mechanism in LiberNT | UNKNOWN | No MT6795 DTB files found in LiberNT or edk2-mtk clones. | Not available. |
| U3 | LiberNT ARM64 boot media build system | UNKNOWN | arm64_boot_media.cmake not found at `D:/Documents/LiberNT/media/boot/arm64_boot_media.cmake`. | Path wrong or file missing. |
| U4 | MT6795 LK boot protocol | UNKNOWN | Requires mtkclient or MediaTek BSP source; grep found no mtkclient references in scope. | Blocked on external source. |
| U5 | gKernelFdtProtocolGuid definition | UNKNOWN | edk2 submodule not initialized; file path to check: `MdeModulePkg/Include/Guid/KernelFdt.h` under `Common/edk2` (https://github.com/tianocore/edk2.git). | Not yet retrieved. |

---

## Final unknowns list

1. **C4 (user DTB)** — BLOCKED ON USER DTB. Do not substitute mainline mt6795.dtsi.
2. **U1** — MT6795 SoC platform definition in LiberNT: UNKNOWN (not found).
3. **U2** — MT6795 DTB filename and mechanism in LiberNT: UNKNOWN (not found).
4. **U3** — LiberNT ARM64 boot media build system (arm64_boot_media.cmake): UNKNOWN (file not found at expected path).
5. **U4** — MT6795 LK boot protocol: UNKNOWN (requires mtkclient/MediaTek BSP).
6. **U5** — gKernelFdtProtocolGuid definition: UNKNOWN (edk2 submodule not initialized).

---

## GitHub Issues — LibreDevice: MT6795 LiberNT Porting

- **Issue #1** — Phase 0: Add QEMU arm64-virt profile to media/boot/arm64_boot_media.cmake
- **Issue #2** — Phase 1: Parse MT6795 preloader MMM\x03 block and determine BootROM signature verification
- **Issue #3** — Phase 2: Request and decompile MT6795 phone DTB from BLU Pure XL
- **Issue #4** — Phase 3: Create Platform/MediaTek/MT6795Pkg using Mu-Mediatek/edk2-mtk templates
- **Issue #5** — Phase 4: Write DXE driver that reads DTB and installs FDT_TABLE_GUID
- **Issue #6** — Overall: Phase status table + constraints + next-actions for MT6795 LiberNT porting
- **Issue #8** — Phase 5: MT6795 Hardware Bring-Up and Boot Verification

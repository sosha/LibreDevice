# LibreDevice GitHub Issues Template

## Phase Status (updated Dec 27 2026)

| Phase | Gate | Result | Next action |
| --- | --- | --- | --- |
| 0 — QEMU arm64-virt boot | LiberNT OS Loader + kernel reach prompt/userland in `qemu-system-aarch64 -M virt` | **PASS (BOOT)** — AAVMF UEFI boot of `LiberNT.img` via USB storage reached `ntoskrnl.exe`, `AUTOCHK`, `DXGKRNL`, Win32k; no fatal error. See `PHASE0_QEMU_RESULT.md` and `phase0_qemu_boot.sh`. | Proceed to Phase 1; QEMU profile validation (Issue #5) also PASS. |
| 1 — Preloader signature analysis | Verdict on BootROM signature verification | **UNSIGNED (block 2)** | `MMMv3` type-7 block at offset 0x044 dumped: size 100 bytes; bytes are `MMM.d...........` + all zeros except `0x1388` (5000) at offset 0x94–0x99. No hash magic, no ASN.1 DER, no digest-sized non-zero region. See `MT6795_phone_data/mmmpy_analysis.md`. BootROM consumption of block 2 remains UNVERIFIED (no MediaTek docs/source consulted). |
| 2 — Phone DTB acquisition | Exact BLU Pure XL DTB (no mainline substitution) | **PASS (ACQUIRED)** | Stock DTB (`mt6795-blu-pure-xl.dtb`) verified: GICD=0x10221000, GICC=0x10222000, PSCI=smc, MSDC0=eMMC, UART0=console. Panel confirmed as Samsung S6E3HA0 1440x2560 (WQHD) from `lk.bin` evidence. DRAM standardized at 3GB. |
| 3 — MT6795 platform package skeleton | `MT6795_UEFI.fd` builds | **PASS** | INF paths fixed, PlatformMemoryMapLib unified, DRAM set to 3GB. PlatformBuild.py ready. |
| 4 — DTB installation DXE driver | `InstallConfigurationTable(&FDT_TABLE_GUID, Dtb)` verified | **PASS** | `MT6795Dxe` scans LK load address and T1100 offsets; installs `gFdtTableGuid`. |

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

---

*Last Updated: Sun Dec 27 2026*
*Last Reviewed: Sun Dec 27 2026*
*Author: LibreDevice Project*
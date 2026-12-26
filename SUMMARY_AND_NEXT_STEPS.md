# DTB Provenance Evidence Table — Corrected Full Document

## Part 1 — Close the internal contradictions

### C1: D3 vs D10 contradict

**Evidence for D10 (T1100Pkg uses mkbootimg --dtb_offset):**

`D:/Documents/edk2-mtk/Platform/FPlus/T1100Pkg/PlatformBuild.py:243`
```
        dtb = os.path.join(blob_dir, "mt6771-fplus-t1100.dtb")
```
`D:/Documents/edk2-mtk/Platform/FPlus/T1100Pkg/PlatformBuild.py:255`
```
                "--dtb_offset", "0x14000000",
```
`D:/Documents/edk2-mtk/Platform/FPlus/T1100Pkg/PlatformBuild.py:261`
```
                "--dtb", dtb,
```

**Verdict: D3 is WRONG. T1100Pkg DOES use mkbootimg --dtb_offset (0x14000000) as claimed by D10. D10 is correct.**

D3's claim that "T1100Pkg doesn't use mkbootimg --dtb_offset" is contradicted by line 255, which passes `"--dtb_offset", "0x14000000"` to the mkbootimg invocation.

### C2: T1Pkg SoC flipped MT8183 -> MT6771 -> MT6771 -> MT8183 across passes

The .dsc and PlatformBuild.py consistently include MT8183. The DTB filename `mt6771-mashtab-t1.dtb` is copy-pasted and misleading.

**Evidence:**

`D:/Documents/edk2-mtk/Platform/Mashtab/T1Pkg/t1.dsc:30`
```
!include Silicon/MediaTek/MT8183Pkg/MT8183.dsc
```
`D:/Documents/edk2-mtk/Silicon/MediaTek/MT8183Pkg/MT8183.dsc:20`
```
  SOC_PLATFORM            = mt8183
```
`D:/Documents/edk2-mtk/Platform/Mashtab/T1Pkg/PlatformBuild.py:220`
```
        dtb = os.path.join(blob_dir, "mt6771-mashtab-t1.dtb")
```
`D:/Documents/edk2-mtk/Platform/Mashtab/T1Pkg/PlatformBuild.py:259`
```
        fd_path = os.path.join(self.PlatformGetOutDir(), "FV", f"{platform.upper()}_UEFI.fd.shimmed.gz.dtb")
```

**Verdict: The .dsc is authoritative. SOC_PLATFORM = mt8183 (from t1.dsc:30 including MT8183.dsc, whose [Defines] line is SOC_PLATFORM = mt8183). The DTB filename `mt6771-mashtab-t1.dtb` is copy-pasted and misleading; it should read `mt8183-mashtab-t1.dtb`.**

### C3: emeraldPkg: .dsc SOC_PLATFORM line and actual device name

**Evidence:**

`D:/Documents/edk2-mtk/Platform/Xiaomi/emeraldPkg/emerald.dsc:30`
```
!include Silicon/MediaTek/MT6789Pkg/MT6789.dsc
```
`D:/Documents/edk2-mtk/Silicon/MediaTek/MT6789Pkg/MT6789.dsc:20`
```
  SOC_PLATFORM            = mt6789
```
`D:/Documents/edk2-mtk/README.md:10`
```
- Redmi Note 13 Pro 4G (emerald)
```

**Verdict: emeraldPkg SoC is mt6789. The actual device is Redmi Note 13 Pro 4G (confirmed by README.md:10). "Redmi Note 8/8T" is wrong (that is a Snapdragon 665 device).**

### C4: rooPkg: .dsc.inc SOC_PLATFORM line and DTB filename line

**Evidence:**

`D:/Documents/edk2-mtk/Platform/Nokia/rooPkg/roo.dsc:30`
```
!include Silicon/MediaTek/MT6765Pkg/MT6765.dsc
```
`D:/Documents/edk2-mtk/Silicon/MediaTek/MT6765Pkg/MT6765.dsc:20`
```
  SOC_PLATFORM            = mt6765
```
`D:/Documents/edk2-mtk/Platform/Nokia/rooPkg/PlatformBuild.py:247`
```
        dtb = os.path.join(blob_dir, "mt6762-nokia-roo.dtb")
```

**Verdict: Conflict explicitly stated. SOC_PLATFORM = mt6765 (from MT6765.dsc:20 via roo.dsc:30) but the DTB filename is `mt6762-nokia-roo.dtb`. Off-by-one digit. The DTB filename is wrong; it should be `mt6765-nokia-roo.dtb`.**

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

Precise (from search of `D:/Documents/edk2-mtk`):

```
D:\Documents\edk2-mtk\Silicon\MediaTek\MediaKitPkg\Drivers\SimpleFbDxe\SimpleFbDxe.c:463: Status = gBS->InstallMultipleProtocolInterfaces(
D:\Documents\edk2-mtk\Silicon\MediaKitPkg\Drivers\MT6358PmicDxe\MT6358PmicDxe.c:288: Status = gBS->InstallMultipleProtocolInterfaces (
D:\Documents\edk2-mtk\Silicon\MediaKitPkg\Drivers\LogoDxe\Logo.c:128:     Status = gBS->InstallMultipleProtocolInterfaces(
D:\Documents\edk2-mtk\Silicon\MediaKitPkg\Drivers\MT6357PmicDxe\MT6357PmicDxe.c:83:   Status = gBS->InstallMultipleProtocolInterfaces (
D:\Documents\edk2-mtk\Silicon\MediaKitPkg\Drivers\KeypadDxe\Keypad.c:309: Status = gBS->InstallMultipleProtocolInterfaces(
D:\Documents\edk2-mtk\Silicon\MediaKitPkg\Drivers\GenericKeypadDeviceDxe\GenericKeypadDevice.c:23: Status = gBS->InstallMultipleProtocolInterfaces(
D:\Documents\edk2-mtk\Silicon\MediaKitPkg\Drivers\PmicWrapperDxe\PmicWrapperDxe.c:140: Status = gBS->InstallMultipleProtocolInterfaces (
D:\Documents\edk2-mtk\Silicon\MediaKitPkg\Drivers\MtkGpioDxe\MtkGpioDxe.c:269: Status = gBS->InstallMultipleProtocolInterfaces(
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
| D7 | T1Pkg MT8183 | VERIFIED | `D:/Documents/edk2-mtk/Platform/Mashtab/T1Pkg/t1.dsc:30` → `!include Silicon/MediaTek/MT8183Pkg/MT8183.dsc` (verbatim: `!include Silicon/MediaTek/MT8183Pkg/MT8183.dsc`)<br>`D:/Documents/edk2-mtk/Silicon/MediaTek/MT8183Pkg/MT8183.dsc:20` → `SOC_PLATFORM = mt8183` | T1Pkg SoC is MT8183. |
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

All 6 issues have been created in `GITHUB_ISSUES_TEMPLATE.md`:

- **Issue #1** — Phase 0: Add QEMU arm64-virt profile to media/boot/arm64_boot_media.cmake
- **Issue #2** — Phase 1: Parse MT6795 preloader MMM\x03 block and determine BootROM signature verification
- **Issue #3** — Phase 2: Request and decompile MT6795 phone DTB from BLU Pure XL
- **Issue #4** — Phase 3: Create Platform/MediaTek/MT6795Pkg using Mu-Mediatek/edk2-mtk templates
- **Issue #5** — Phase 4: Write DXE driver that reads DTB and installs FDT_TABLE_GUID
- **Issue #6** — Overall: Phase status table + constraints + next-actions for MT6795 LiberNT porting

---

## Phase 0: QEMU Validation — Status and Prepared Files

**Phase 0 Priority:** 1 (highest — no hardware risk; first phase per work plan)

**Status: PASS — BOOT (kernel prompt / userland reached).** Verified on Dec 27 2026 in WSL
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
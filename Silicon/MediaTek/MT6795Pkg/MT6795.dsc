# MT6795Pkg/MT6795.dsc
# MediaTek MT6795 (Helio X10) SoC platform

[Defines]
  SOC_PLATFORM            = mt6795
  USE_PHYSICAL_TIMER      = TRUE
  HAS_BROKEN_TIMER        = FALSE

!include MediaTekPkg/MediaTekCommonDsc.inc

[BuildOptions.common]
  # Freestanding errno.h for MediaTekPkg/Drivers/RamDiskDxe (7zip 2024 sources);
  # WSL lacks libc6-dev-arm64-cross so GCC would otherwise use host glibc headers.
  GCC:*_*_AARCH64_CC_FLAGS = -I$(WORKSPACE)/../Silicon/MediaTek/MT6795Pkg/Include/Compat

[PcdsFixedAtBuild.common]
  # Timer (arm,armv8-timer in stock DT: interrupts 13, 14, 11, 10; clock-frequency = 0xC65D40 = 13 MHz)
  gArmTokenSpaceGuid.PcdArmArchTimerFreqInHz|13000000
  gArmTokenSpaceGuid.PcdArmArchTimerSecIntrNum|29
  gArmTokenSpaceGuid.PcdArmArchTimerIntrNum|30
  gArmTokenSpaceGuid.PcdArmArchTimerVirtIntrNum|27
  gArmTokenSpaceGuid.PcdArmArchTimerHypIntrNum|26

  # GIC-400 (from phone DT: GICD 0x10221000, GICC 0x10222000)
  gArmTokenSpaceGuid.PcdGicDistributorBase|0x10221000
  gArmTokenSpaceGuid.PcdGicInterruptInterfaceBase|0x10222000

  # 8x Cortex-A53 in 2 clusters (CCI-400)
  gArmPlatformTokenSpaceGuid.PcdCoreCount|8
  gArmPlatformTokenSpaceGuid.PcdClusterCount|2

[LibraryClasses.common]
  KeypadDeviceImplLib|MT6795Pkg/Library/KeypadDeviceImplLib/KeypadDeviceImplLib.inf
  PlatformPeiLib|MT6795Pkg/Library/PlatformPeiLib/PlatformPeiLib.inf
  PlatformPrePiLib|MT6795Pkg/Library/PlatformPrePiLib/PlatformPrePiLib.inf
  MtkGpioImplLib|MT6795Pkg/Library/MtkGpioImplLib/MtkGpioImplLib.inf
  PmicWrapperImplLib|MT6795Pkg/Library/PmicWrapperImplLib/PmicWrapperImplLib.inf
  PlatformMemoryMapLib|MT6795Pkg/Library/PlatformMemoryMapLib/PlatformMemoryMapLib.inf

[Components.common]
  MediaTekPkg/Drivers/MtkGpioDxe/MtkGpioDxe.inf
  MT6795Pkg/DXE/MT6795Dxe.inf

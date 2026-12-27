# MT6795Pkg/MT6795.dsc
# MediaTek MT6795 (Helio X10) SoC platform

[Defines]
  SOC_PLATFORM            = mt6795
  USE_PHYSICAL_TIMER      = TRUE
  HAS_BROKEN_TIMER        = FALSE

!include MediaTekPkg/MediaTekCommonDsc.inc

[PcdsFixedAtBuild.common]
  # Timer (arm,armv8-timer in stock DT: interrupts 13, 14, 11, 10)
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
  PlatformMemoryMapLib|Silicon/MediaTek/MT6795Pkg/Library/PlatformMemoryMapLib/PlatformMemoryMapLib.inf

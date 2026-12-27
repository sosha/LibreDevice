# MT6795Pkg/MT6795Pkg.dsc
# MediaTek MT6795 (Helio X10) platform definition

[Defines]
PLATFORM_NAME                  = MT6795
PLATFORM_GUID                  = 98F65BE4-5A6E-4F0D-94D6-888AF8BE17DD
PLATFORM_VERSION               = 0.1
DSC_SPECIFICATION              = 0x00010019
OUTPUT_DIRECTORY               = Build/$(PLATFORM_NAME)
SUPPORTED_ARCHITECTURES        = AARCH64
BUILD_TARGETS                  = DEBUG|RELEASE
SKUID_IDENTIFIER               = DEFAULT
FLASH_DEFINITION               = MT6795Pkg/MT6795Pkg.fdf
DEVICE_DXE_FV_COMPONENTS       = MT6795Pkg/MT6795Pkg.fdf.inc

[PcdsFixedAtBuild.common]
gArmTokenSpaceGuid.PcdSystemMemoryBase|0x40000000
gArmTokenSpaceGuid.PcdSystemMemorySize|0xC0000000 # 3GB
gArmTokenSpaceGuid.PcdCpuVectorBaseAddress|0x40C40000
gEmbeddedTokenSpaceGuid.PcdPrePiStackBase|0x40C00000
gEmbeddedTokenSpaceGuid.PcdPrePiStackSize|0x00040000
gMediaTekTokenSpaceGuid.PcdUefiMemPoolBase|0x40C50000
gMediaTekTokenSpaceGuid.PcdUefiMemPoolSize|0x075b0000
gMT6795SoCPkgTokenSpaceGuid.PcdDeviceTreeStore|0x0  # 0 = use scan fallback in MT6795Dxe

  # Simple Framebuffer (BLU Pure XL: Samsung S6E3HA0 1440x2560 WQHD AMOLED)
  gMediaTekTokenSpaceGuid.PcdMipiFrameBufferWidth|1440
  gMediaTekTokenSpaceGuid.PcdMipiFrameBufferHeight|2560
  gMediaTekTokenSpaceGuid.PcdMipiFrameBufferAddress|0x7ec50000

!include Silicon/MediaTek/MT6795Pkg/MT6795.dsc
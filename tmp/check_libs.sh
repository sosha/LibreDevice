#!/bin/bash
for d in PlatformPeiLib PlatformPrePiLib KeypadDeviceImplLib MtkGpioImplLib PmicWrapperImplLib; do
  echo "===== $d ====="
  cat "/mnt/d/Documents/LibreDevice/edk2-mtk2/Silicon/MediaTek/MT8183Pkg/Library/$d"/*.inf
  echo
done
echo "=== headers DeviceConfigurationMap users ==="
grep -rln "DeviceConfigurationMap" /mnt/d/Documents/LibreDevice/edk2-mtk2/Silicon/MediaTek/MT8183Pkg/Library/ 2>/dev/null

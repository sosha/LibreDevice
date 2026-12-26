#!/bin/bash
cd /mnt/d/Documents/LibreDevice/edk2-mtk2 || exit 1
# Local clone on a Windows filesystem: shell scripts have CRLF endings.
find Common/edk2 \( -name "*.sh" -o -name "BuildEnv" \) -exec sed -i 's/\r$//' {} +
find Common/edk2/BaseTools/BinWrappers -type f -exec sed -i 's/\r$//' {} + 2>/dev/null || true
export WORKSPACE=/mnt/d/Documents/LibreDevice/edk2-mtk2
export EDK_TOOLS_PATH=/mnt/d/Documents/LibreDevice/edk2-mtk2/Common/edk2/BaseTools
export PACKAGES_PATH="/mnt/d/Documents/LibreDevice:/mnt/d/Documents/LibreDevice/MediaTek:/mnt/d/Documents/LibreDevice/Silicon/MediaTek:/mnt/d/Documents/LibreDevice/edk2-mtk2/Platform/Mashtab:/mnt/d/Documents/LibreDevice/edk2-mtk2/Common/edk2:/mnt/d/Documents/LibreDevice/edk2-mtk2/Common/edk2-platforms:/mnt/d/Documents/LibreDevice/edk2-mtk2/Silicon/MediaTek"
source Common/edk2/edksetup.sh >/tmp/edksetup.log 2>&1 || true
echo "WORKSPACE=$WORKSPACE"
echo "PACKAGES_PATH=$PACKAGES_PATH"
which build || { cat /tmp/edksetup.log; exit 1; }
mkdir -p Conf
for f in build_rule tools_def target; do
  [ -f "Conf/$f.txt" ] || cp "Common/edk2/BaseTools/Conf/$f.template" "Conf/$f.txt"
done
ls Conf/
build -p MT6795Pkg/MT6795Pkg.dsc -a AARCH64 -t GCC5 -b DEBUG -D FD_BASE=0x50000000 -D FD_SIZE=0x00700000 -n 4 2>&1 | tail -80
echo "BUILD_EXIT:${PIPESTATUS[0]}"

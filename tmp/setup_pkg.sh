#!/bin/bash
set -e
P=/mnt/d/Documents/LibreDevice/MediaTek/MT6795Pkg
T=/mnt/d/Documents/LibreDevice/edk2-mtk2/Platform/Mashtab/T1Pkg
mkdir -p "$P/Library/PlatformMemoryMapLib" "$P/Blob"
cp "$T/t1.fdf" "$P/MT6795Pkg.fdf"
cp "$T/Apriori.fdf.inc" "$P/Apriori.fdf.inc"
cp "$T/Library/PlatformMemoryMapLib/PlatformMemoryMapLib.inf" "$P/Library/PlatformMemoryMapLib/"
cp "$T/Library/PlatformMemoryMapLib/PlatformMemoryMapLib.c" "$P/Library/PlatformMemoryMapLib/"
cp /mnt/d/Documents/LibreDevice/MT6795_phone_data/stock_boot_dtb.dtb "$P/Blob/mt6795-blu-pure-xl.dtb"
python3 - "$P/MT6795Pkg.fdf" <<'PY'
import pathlib, sys
p = pathlib.Path(sys.argv[1])
t = p.read_text()
t = t.replace("T1_UEFI", "MT6795_UEFI").replace("T1Pkg/Apriori.fdf.inc", "MT6795Pkg/Apriori.fdf.inc")
p.write_text(t)
print("fdf adapted")
PY
find "$P" -type f | sort
sha256sum "$P/Blob/mt6795-blu-pure-xl.dtb" /mnt/d/Documents/LibreDevice/MT6795_phone_data/stock_boot_dtb.dtb

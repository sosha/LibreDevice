#!/bin/bash
set -u
cd /mnt/d/Documents/AINAOS/backups/stock-20261130
for f in boot.img nvram.img lk.img recovery.img seccfg.img proinfo.img; do
  printf "%s  " "$f"
  sha256sum "$f" | awk '{print $1}'
done
echo "=== manifest expected (core) ==="
grep -aE ' (boot|nvram|lk|recovery|seccfg|proinfo)\.img' MANIFEST.sha256 | tr -d '\r'

echo "=== candidate image headers ==="
python3 - <<'PY'
import struct
for path in ["/mnt/d/Documents/AINAOS/build/boot-kshell.img",
             "/mnt/d/Documents/AINAOS/build/boot.img",
             "/mnt/d/Documents/AINAOS/backups/stock-20261130/boot.img"]:
    with open(path,"rb") as fh:
        hdr=fh.read(2048)
    magic=hdr[:8]
    ks,ka,rs,ra,ss,sa,ta,ps = struct.unpack_from("<IIIIIIII", hdr, 8)
    print(path)
    print(f"  magic={magic!r} kernel_size=0x{ks:x} kernel_addr=0x{ka:x} ramdisk=0x{rs:x}@0x{ra:x} page=0x{ps:x} cmdline={hdr[64:576].split(bytes([0]))[0]!r}")
PY
echo "=== sizes ==="
stat -c "%s %n" /mnt/d/Documents/AINAOS/build/boot-kshell.img /mnt/d/Documents/AINAOS/build/boot.img /mnt/d/Documents/AINAOS/backups/stock-20261130/boot.img

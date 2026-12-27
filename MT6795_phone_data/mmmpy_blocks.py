data = open('/mnt/d/Documents/LibreDevice/MT6795_phone_data/preloader_gionee6795_lwt_l1.bin','rb').read()
print("file size:", hex(len(data)))

def dump(start, length, label):
    print(f"\n=== {label} @ 0x{start:x} ({length} bytes) ===")
    chunk = data[start:start+length]
    for i in range(0, len(chunk), 16):
        row = chunk[i:i+16]
        print(f"0x{start+i:04x}: " + " ".join(f"{b:02x}" for b in row).ljust(48) +
              "  " + "".join(chr(b) if 32<=b<127 else '.' for b in row))

# MMM chain blocks
dump(0x044, 100, "block2 MMMv3 type7 @0x44 (target block)")
dump(0xa8, 0x214, "block3 MMMv1 type3 @0xa8")
dump(0x2bc, 0x14, "block4 MMMv1 type2 @0x2bc")
dump(0x2d0, 0x30, "block5 MMMv1 type8 @0x2d0")
dump(len(data)-128, 128, "file tail (last 128 bytes)")

EOF
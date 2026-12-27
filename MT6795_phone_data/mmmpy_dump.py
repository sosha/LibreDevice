data = open('/mnt/d/Documents/LibreDevice/MT6795_phone_data/preloader_gionee6795_lwt_l1.bin','rb').read()
start = 0x044
length = 100
chunk = data[start:start+length]
print("len:", len(chunk))
for i in range(0, len(chunk), 16):
    row = chunk[i:i+16]
    print(f"0x{start+i:04x}: " + " ".join(f"{b:02x}" for b in row).ljust(48) + "  " + "".join(chr(b) if 32<=b<127 else '.' for b in row))

EOF
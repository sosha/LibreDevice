#!/usr/bin/env python3
import hashlib
import struct

path = "/mnt/d/Documents/LibreDevice/MT6795_phone_data/preloader_gionee6795_lwt_l1.bin"
data = open(path, "rb").read()
print("len", len(data), hex(len(data)))

ident = data[8:20]
file_ver, file_type = struct.unpack_from("<IH", data, 0x14)
flash_dev = data[0x1A]
sig_type = data[0x1B]
load_addr, file_len, max_size, content_off, sig_len, jump_off, attr = struct.unpack_from(
    "<IIIIIII", data, 0x1C
)
print("ident", ident)
print(
    "file_ver=%d file_type=%d flash_dev=%d sig_type=%d" % (file_ver, file_type, flash_dev, sig_type)
)
print(
    "load_addr=%#x file_len=%#x max_size=%#x content_off=%#x sig_len=%#x jump_off=%#x attr=%#x"
    % (load_addr, file_len, max_size, content_off, sig_len, jump_off, attr)
)
print("file_len matches", file_len == len(data))

sig_off = file_len - sig_len
sig = data[sig_off:file_len]
print("sig_off", hex(sig_off))
print("sig[0:32]", sig[:32].hex())
print("sig[-32:]", sig[-32:].hex())

regions = {
    "mmm03": data[0x44 : 0x44 + 0x64],
    "type3": data[0xA8 : 0xA8 + 0x214],
    "sig": sig,
    "head": data[:0x300],
}
for name, blob in regions.items():
    hits = []
    for i in range(len(blob) - 1):
        if blob[i] == 0x30 and blob[i + 1] in (0x81, 0x82):
            hits.append(i)
    nonzero = sum(1 for x in blob if x)
    print(name, "asn1", hits[:10], "nonzero", nonzero, "len", len(blob))

ranges = [
    ("exclude_sig", 0, sig_off),
    ("exclude_last32", 0, file_len - 32),
    ("content_to_sig", content_off, sig_off),
    ("content_to_end32", content_off, file_len - 32),
    ("head_to_sig", 0, sig_off),
]
for label, start, end in ranges:
    digest = hashlib.sha256(data[start:end]).digest()
    print(
        label,
        digest.hex(),
        "tail32",
        digest == data[-32:],
        "sig32",
        digest == sig[-32:],
        "in_sig",
        digest in sig,
    )
    d1 = hashlib.sha1(data[start:end]).digest()
    print(" ", "sha1", d1.hex(), "in_sig", d1 in sig)

print("--- mmm03 body after 8-byte hdr ---")
body = data[0x4C : 0xA8]
print("u32s", [hex(struct.unpack_from("<I", body, i)[0]) for i in range(0, len(body), 4)])

print("--- type 0x0003 first 64 after hdr ---")
print(data[0xB0 : 0xB0 + 64].hex())
print("u32 at +8", hex(struct.unpack_from("<I", data, 0xB0)[0]))

print("--- tail 0x140 ---")
base = file_len - 0x140
tail = data[base:file_len]
for off in range(0, len(tail), 16):
    chunk = tail[off : off + 16]
    hexp = " ".join("%02X" % x for x in chunk)
    asc = "".join(chr(x) if 32 <= x < 127 else "." for x in chunk)
    print("%08X  %-48s |%s|" % (base + off, hexp, asc))

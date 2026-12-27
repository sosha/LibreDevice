# MMM block chain analysis — preloader_gionee6795_lwt_l1.bin (Dec 27 2026)

Source: `D:\Documents\LibreDevice\MT6795_phone_data\preloader_gionee6795_lwt_l1.bin` (165976 bytes).
Tool: `MT6795_phone_data/parse_mmm.ps1` + `mmmpy_blocks.py`.

## MMM block chain

| Block | Offset | Magic | Ver | Size | Type | Meaning |
| --- | --- | --- | --- | --- | --- | --- |
| 0 | 0x0000 | MMM | 1 | 56 | 0x0 | FILE_INFO |
| 1 | 0x0038 | MMM | 1 | 12 | 0x1 | (header) |
| 2 | **0x0044** | **MMM** | **3** | **100** | **0x7** | target block |
| 3 | 0x00A8 | MMM | 1 | 532 | 0x3 | starts with 32-byte random-looking region |
| 4 | 0x02BC | MMM | 1 | 20 | 0x2 | |
| 5 | 0x02D0 | MMM | 1 | 48 | 0x8 | |

Chain ends at 0x0300; remainder of file is boot image / misc data.

## Block 2 dump (offset 0x44, 100 bytes) — the block Issue #3 asks for

```
0x0044: 4d 4d 4d 03 64 00 07 00 90 01 00 00 00 00 00 00   MMM.d...........
0x0054: 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00   ................
0x0064: 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00   ................
0x0074: 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00   ................
0x0084: 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00   ................
0x0094: 00 00 00 00 00 00 00 00 88 13 00 00 00 00 00 00   ................
0x00a4: 00 00 00 00                                       ....
```

- `4d 4d 4d` = "MMM", version `03`, size `0x0064` (100), type `0x0007`
- Bytes 0x48–0x93: all zeros
- Bytes 0x94–0x99: `88 13 00 00` little-endian = `0x1388` = 5000 decimal
- Remainder zeros

## Format identification

The block contains no ASN.1 DER markers (no `30 xx` SEQUENCE tag, no `02 xx` INTEGER, no `31 xx` SET), no recognizable hash magic, and no digest-sized non-zero region other than the single `0x1388` (5000) value. It reads as a parameter/configuration record (version 3, size 100, type 7), not a signature block.

Block 3 (offset 0xa8, type 3, size 532) contains a 32-byte high-entropy region starting at 0xb0 (`cf 28 7f ...`) followed by more data; this is the candidate signature-like block, but Issue #3 targets block 2 at 0x44 per `parse_mmm.ps1`.

## Verdict

For block 2 at offset 0x44: **UNSIGNED** — no signature scheme detected (no hash magic, no ASN.1 DER, no digest-sized non-zero region).

Confidence: moderate — bytes verified against the actual preloader file (offset 0x44, 100 bytes) and MMM chain traversed with `parse_mmm.ps1`; no BootROM source or MediaTek docs were consulted for whether the BootROM consumes block 2 at all, so a "BootROM verifies" verdict remains UNVERIFIED on that dimension.

## Files created
- `MT6795_phone_data/mmmpy_dump.py` — block 2 hex+ASCII dump
- `MT6795_phone_data/mmmpy_blocks.py` — full MMM chain block dumps
- `MT6795_phone_data/mmmpy_analysis.md` — this verdict summary

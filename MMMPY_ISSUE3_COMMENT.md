**Verdict: UNSIGNED** — no signature scheme detected in block 2 (offset 0x044).

## What was verified

Parsed the MMM block chain of `MT6795_phone_data/preloader_gionee6795_lwt_l1.bin` (165976 bytes) with `parse_mmm.ps1` and `mmmpy_blocks.py`:

| Block | Offset | Ver | Size | Type |
| --- | --- | --- | --- | --- |
| 0 | 0x0000 | 1 | 56 | 0x0 (FILE_INFO) |
| 1 | 0x0038 | 1 | 12 | 0x1 |
| 2 | **0x0044** | **3** | **100** | **0x7** |
| 3 | 0x00A8 | 1 | 532 | 0x3 |
| 4 | 0x02BC | 1 | 20 | 0x2 |
| 5 | 0x02D0 | 1 | 48 | 0x8 |

Chain ends at 0x0300.

### Block 2 dump (offset 0x44, 100 bytes) — the block referenced by Issue #3

```
0x0044: 4d 4d 4d 03 64 00 07 00 90 01 00 00 00 00 00 00   MMM.d...........
0x0054: 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00   ................
0x0064: 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00   ................
0x0074: 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00   ................
0x0084: 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00   ................
0x0094: 00 00 00 00 00 00 00 00 88 13 00 00 00 00 00 00   ................
0x00a4: 00 00 00 00                                       ....
```

- Magic `4d 4d 4d` = "MMM", version `03`, size `0x0064` (100), type `0x0007`
- Bytes 0x48–0x93: all zeros
- Bytes 0x94–0x99: `88 13 00 00` LE = `0x1388` = 5000 decimal
- Remainder zeros

## Format identification

No ASN.1 DER markers (no `30 xx` SEQUENCE tag, no `02 xx` INTEGER, no `31 xx` SET), no recognizable hash magic, and no digest-sized non-zero region other than the single `0x1388` value. Block 2 reads as a parameter/configuration record, not a signature block.

Block 3 (offset 0xa8, type 3) contains a 32-byte high-entropy region starting at 0xb0 (`cf 28 7f ...`) — the candidate signature-like block — but Issue #3 targets block 2 at offset 0x44 per `parse_mmm.ps1`.

## Verdict

For block 2 at offset 0x44: **UNSIGNED** — no signature scheme detected (no hash magic, no ASN.1 DER, no digest-sized non-zero region).

Confidence: moderate — bytes verified against the actual preloader file (offset 0x44, 100 bytes) and MMM chain traversed with `parse_mmm.ps1`. BootROM consumption of block 2 remains UNVERIFIED on the "BootROM verifies" dimension; no MediaTek BootROM docs or LK source consulted.

## Files added
- `MT6795_phone_data/mmmpy_dump.py` — block 2 hex+ASCII dump
- `MT6795_phone_data/mmmpy_blocks.py` — full MMM chain block dumps
- `MT6795_phone_data/mmmpy_analysis.md` — verdict summary

Gate: Phase 1 verdict recorded as UNSIGNED for block 2; BootROM-verification question remains open pending MediaTek docs/source.

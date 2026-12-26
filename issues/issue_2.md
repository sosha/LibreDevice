# Issue #2 — Phase 1: Preloader signature analysis (parallel gate)

**Title:** Parse MT6795 preloader MMM\x03 block and determine BootROM signature verification

**Priority:** 2 (parallel gate; begins after Phase 0 starts)

**Goal:** Determine whether MT6795 BootROM verifies the preloader signature, and whether custom firmware routes are viable.

**Requirements:**
- 1.1: Parse the MMM\x03 block at offset 0x044 (100 bytes) of the preloader (`gionee6795`). Show hex + ASCII dump.
- 1.2: Identify hash magic, ASN.1 DER, or raw digest format.
- 1.3: Determine whether MT6795 BootROM verifies that signature (search MediaTek BSP docs, MT6795 LK source, or community reports at xda/forum).
- Gate: If BootROM verifies and no bypass exists, report that custom preloader/BootShim routes are closed and stop before Phase 3.

**Expected deliverables:**
- Hex+ASCII dump of the MMM\x03 block.
- Verdict: SIGNED_UNSUPPORTED / SIGNED_WITH_BYPASS / UNSIGNED / UNKNOWN.
- If signed: what signature scheme.

# Issue #6 — Overall: Phase status table and constraints

**Title:** Phase status table + constraints + next-actions for MT6795 LiberNT porting

**Priority:** 5 (meta-issue; tracks all phases)

**Requirements:**
- 5.1: Maintain a status table for all phases (0-5) with columns: Phase | Gate | Result (PASS/FAIL/BLOCKED) | Next action.
- 5.2: Document all constraints:
  - No `--depth` clones; full git history.
  - No `mt6795.dtsi` substitution for phone DTB (C4 BLOCKED ON USER DTB).
  - Every claim verified against clone before reliance.
  - No timelines in reports.
  - If a phase's gate fails, stop and report rather than continuing.
  - Mark assumptions not backed by file:line as UNVERIFIED.
  - 5.3: Record open unknowns: MT6795 BootROM preloader signature verification (Phase 1 gate), phone DTB availability (Phase 2 gate).
- 5.4: Finalize and publish all six issue drafts.

**Expected deliverables:**
- Status table markdown with all phase results.
- Full constraints list.
- Next-action summary (what to do after each gate).

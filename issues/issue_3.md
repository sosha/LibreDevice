# Issue #3 — Phase 2: Acquire the phone DTB (user action, blocks hardware bring-up)

**Title:** Request and decompile MT6795 phone DTB from BLU Pure XL

**Priority:** 3 (user-blocked; must not substitute mainline mt6795.dtsi)

**Goal:** Acquire the exact device-tree blob from the physical phone (BLU Pure XL, MT6795 / Helio X10) for platform package development.

**Requirements:**
- 2.1: Ask the user to extract the DTB via one of:
  - `adb shell "cat /sys/firmware/fdt" > fdt.dtb`
  - Extract from boot image with `mtkclient`.
- 2.2: Decompile with `dtc` and confirm:
  - Interrupt-controller compatible and reg tuples (GICD vs GICC).
  - MMC nodes (which is internal eMMC).
  - PSCI node compatible/method.
  - Each /cpus child's enable-method.
  - UART compatible/base.
- Gate: Do NOT substitute mainline `mt6795.dtsi`. Without the phone DTB, C4 stays BLOCKED and hardware bring-up cannot proceed.

**Expected deliverables:**
- DTB file contents (or user-supplied decompiled DTS).
- List of confirmed hardware nodes (GIC, MSDC, PSCI, UART, CPUs).
- Verdict: DTB_ACQUIRED / DTB_UNAVAILABLE.

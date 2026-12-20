---
name: ask-before-assuming
description: User wants analysis decisions proposed and confirmed before they are applied
metadata:
  node_type: memory
  type: feedback
  modified: 2026-12-20T04:06:49.704Z
---

Propose analytic choices (coding, variable handling, functional form, missing-data strategy) as recommendations and wait for the user's agreement before implementing them. The user works step by step (Step 1, 2a, 2b, 2c...) and states scope per step.

**Why:** DrPH survival-analysis assignment where the group is accountable for every assumption; the user said "ask me before assuming anything" and "don't change anything until I agree".

**How to apply:** do the requested checks/work, present findings with a clear recommendation, and only change the model setup after an explicit yes. Verify numbers independently (e.g., hand-coded KM) and report discrepancies.

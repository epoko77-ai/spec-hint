---
name: spec-hint
description: >-
  Score tasks on the DSRA 0-8 rubric (3 tiers: low/med/high + Hard VETO) before
  starting, review weekly calibration patterns, or install and toggle the
  ultra-lightweight spec-hint global rule across Claude Code, Codex CLI, and
  Antigravity. Always-on 1-line footers live in the global rule; load this
  skill for pre-task DSRA audits and management.
version: 0.2.0
---

# spec-hint (v0.2)

## Why Hybrid (Global Rule + Skill)

Skills load on demand (**active**), whereas global rules apply on every turn (**passive**). `spec-hint` keeps a 4-line global rule (~160 tokens) for the per-turn DSRA footer, and keeps the full scoring matrix, trap cases, and pre-task audit workflow in this skill.

## Pre-Task DSRA Audit (On-Demand)

When asked what model/effort tier to use *before* starting a task:

1. Read [references/criteria.md](./references/criteria.md) and score **D**, **S**, **R**, **A** (`0–2` each, total `0–8`).
2. Check **Hard VETO** (`R=2` or concurrency/unknown-root-cause bugs) and **Retry-Loop Guard** (<85% 1-shot confidence → bump up 1 tier).
3. Reply with one DSRA-scored line plus a 1-sentence justification:
   - `[Spec Hint: lightweight(<model>) / low | X/8 (D·S·R·A) — <reason>]`
   - `[Spec Hint: standard(<model>) / med | X/8 (D·S·R·A) — <reason>]`
   - `[Spec Hint: full-spec(<model>) / high | X/8 (D·S·R·A) [· VETO:R2] — <reason>]`
   - `[Spec Hint: keep current — borderline | X/8 (D·S·R·A) — <reason>]`

## Weekly Calibration Review (Optional)

When asked to review recent task complexity, group the user's common task types into `low` (`0–2/8`), `med` (`3–4/8`), and `high` (`5–8/8` or `VETO`) so they can set default session presets and turn off the footer once calibrated.

## Install / Toggle / Status

```bash
./install.sh --status                                # check rule & skill status
./install.sh --lang ko --agents auto                 # enable Korean rule + skill
./install.sh --lang en --agents claude,codex,agy     # enable English rule + skill
./uninstall.sh --rule-only --agents auto             # keep skill, remove footer rule
./uninstall.sh --agents auto                         # remove both rule and skill
```

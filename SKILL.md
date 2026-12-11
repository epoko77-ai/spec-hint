---
name: spec-hint
description: Pre-task DSRA 0-8 spec audit (low/med/high + VETO), weekly calibration review, and install/toggle for the spec-hint global rule.
version: 0.2.3
---

# spec-hint (v0.2.3)

## Why Hybrid (Global Rule + Skill)

Skills load on demand (**active**), whereas global rules apply on every turn (**passive**). `spec-hint` keeps a 4-line global rule (~140-180 tokens) for the per-turn DSRA footer, and keeps the full scoring matrix, trap cases, and pre-task audit workflow in this skill.

## Pre-Task DSRA Audit (On-Demand)

When asked what model/effort tier to use *before* starting a task:

1. Read [references/criteria.md](./references/criteria.md) and score **D**, **S**, **R**, **A** (`0–2` each, total `0–8`).
2. Check **Hard VETO** (`R=2` or concurrency/unknown-root-cause bugs) and **Retry-Loop Guard** (<85% 1-shot confidence → bump up 1 tier).
3. Always use **only the current platform's native model names** (never recommend another vendor's model — e.g., `Haiku/Sonnet/Opus` in Claude Code, `GPT-5-mini/GPT-5/GPT-5-pro` in Codex CLI, `Flash/Flash-High/Pro` in Antigravity).
4. Reply with one clean, zero-inner-paren line (reason ≤ 5 words / 15자):
   - `[Spec Hint: low · <Model> · X/8 D?S?R?A? — short reason]`
   - `[Spec Hint: med · <Model> · X/8 D?S?R?A? — short reason]`
   - `[Spec Hint: high · <Model> · X/8 D?S?R?A? [· VETO] — short reason]`
   - `[Spec Hint: keep current · X/8 — borderline]`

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

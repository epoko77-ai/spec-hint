---
name: spec-hint
description: Pre-task 2D DSRA spec audit (Model x Effort + VETO), weekly calibration review, and install/toggle for the spec-hint global rule.
version: 0.3.0
---

# spec-hint (v0.3.0)

## Why Hybrid (Global Rule + Skill)

Skills load on demand (**active**), whereas global rules apply on every turn (**passive**). `spec-hint` keeps a 4-line global rule (~160 tok) for the per-turn 2D footer (`Model × Effort`), and keeps the full scoring matrix, model catalog, and pre-task audit workflow here.

## Pre-Task 2D Audit (On-Demand)

When asked what model and reasoning effort to use *before* starting a task:

1. Read [references/criteria.md](./references/criteria.md) and score **D**, **S**, **R**, **A** (`0–2` each).
2. Route **Model** via `S+R+A` (`0–1` Light, `2–4` Workhorse, `5–6` or `VETO` Heavy) and **Effort** via `D` (`0` low, `1` medium, `2` high, `2+VETO` xhigh). Bump +1 step if `<85%` 1-shot confidence.
3. Use **only** the active platform's native models from `models.json` (`Haiku 5.5/Sonnet 5.5/Opus 5.5`, `GPT-6 Luna/GPT-6.2 Sol/GPT-6.2 Astra`, `Hydrogen/Neon/Carbon`).
4. Reply with 1 zero-inner-paren line (reason ≤ 5 words / 15자):
   - `[Spec Hint: <Model> · <low|medium|high|xhigh> · D?S?R?A? [· VETO] — reason]`
   - `[Spec Hint: keep current · D?S?R?A? — borderline]`

## Weekly Calibration Review (Optional)

Group recent tasks into 2D `Model × Effort` buckets (`Light+low`, `Workhorse+low/high`, `Heavy+medium/xhigh`) so the user can tune session presets and remove the footer once calibrated.

## Install / Toggle / Status

```bash
./install.sh --status
./install.sh --lang ko --agents auto
./install.sh --lang en --agents claude,codex,agy
./uninstall.sh --rule-only --agents auto
./uninstall.sh --agents auto
```

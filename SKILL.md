---
name: spec-hint
description: >-
  Estimate optimal model tier and reasoning effort before a task, or install,
  toggle, and customize the ultra-lightweight spec-hint global rule across
  Claude Code, Codex CLI, and Antigravity. Always-on 1-line footers live in the
  global rule; load this skill for on-demand pre-task spec audits and setup.
version: 0.1.0
---

# spec-hint

## Why Hybrid (Global Rule + Skill)

Skills load on demand (**active**), whereas global rules apply on every turn (**passive**). `spec-hint` keeps a 3-line global rule (~110-130 tokens) for the per-turn 1-line footer, and uses this skill only when requested for pre-task audits or management.

## Pre-Task Spec Audit (On-Demand)

When the user asks what model/effort tier to use *before* starting a task:

1. Read [references/criteria.md](./references/criteria.md) and score the 4 axes: reasoning depth, context scope, failure cost, and requirement clarity.
2. Never downgrade planning, architecture, complex debugging, multi-file changes, or high-risk work.
3. Reply with one recommendation line plus a 1-sentence justification:
   - `[Spec Hint: lightweight(<model>) / low — <reason>]`
   - `[Spec Hint: full-spec(<model>) / high — <reason>]`
   - `[Spec Hint: keep current — borderline]`

## Install / Toggle / Status

Run from the `spec-hint` repo (or pass `--home <dir>`):

```bash
./install.sh --status                                # check rule & skill status
./install.sh --lang ko --agents auto                 # enable Korean rule + skill
./install.sh --lang en --agents claude,codex,agy     # enable English rule + skill
./uninstall.sh --rule-only --agents auto             # keep skill, remove footer rule
./uninstall.sh --agents auto                         # remove both rule and skill
```

## Customize

- **3-Tier Mode (`low / medium / high`)**: Add a `mid` tier (e.g., `Sonnet` / `standard`) inside the `<!-- spec-hint:start -->` block for well-scoped single-file implementations or unit tests.
- **Calibration Complete**: After 1-2 weeks, once your intuition is calibrated, run `./uninstall.sh --rule-only` (or `./uninstall.sh`) to remove the footer cleanly.

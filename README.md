# spec-hint

> **Ultra-lightweight (~160 tok) global rule + Agent Skill that scores every AI task on a quantitative DSRA 0–8 rubric (`low / med / high` + Hard VETO)**

**English** · [한국어](README.ko.md)

[![Turn-1: ~160 tok](https://img.shields.io/badge/Turn--1-~160_tok-10B981.svg)](#how-it-works)
[![Rubric: DSRA 0-8 · 3 Tiers](https://img.shields.io/badge/rubric-DSRA%200--8%20%C2%B7%203%20Tiers-F59E0B.svg)](#dsra-08-rubric--3-tier-routing)
[![Agents: Claude · Codex · agy](https://img.shields.io/badge/agents-Claude%20%C2%B7%20Codex%20%C2%B7%20agy-6366F1.svg)](#quick-install)
[![License: MIT](https://img.shields.io/badge/License-MIT-yellow.svg)](LICENSE)

<p align="center">
  <img src="assets/demo.gif" alt="spec-hint 18s DSRA demo" width="840" />
  <br />
  <sub>18s demo · 1-line install, 3-tier DSRA scoring (low / med / high), and Hard VETO trap-case protection</sub>
</p>

```text
# Claude Code (Haiku · Sonnet · Opus)
[Spec Hint: low · Haiku · 1/8 D0S1R0A0 — typo & format]
[Spec Hint: high · Opus · 4/8 D1S0R2A1 · VETO — billing SQL]

# Codex CLI (GPT-5-mini · GPT-5 · GPT-5-pro)
[Spec Hint: med · GPT-5 · 4/8 D1S1R1A1 — scoped tests]

# Antigravity / agy (Flash · Flash-High · Pro)
[Spec Hint: low · Flash · 1/8 D0S1R0A0 — single-file lookup]
[Spec Hint: keep current · 3/8 — borderline]
```

---

## Why `spec-hint`?

Most "model selection tips" fail because they rely on vague intuition (*"use a small model for short tasks"*). In practice, **short tasks can be catastrophic** (a 1-line `WHERE` clause in SQL) while **long tasks can be trivial** (converting 500 lines of JSON to YAML).

`spec-hint` replaces guesswork with a **DSRA 0–8 quantitative rubric**, **3-tier routing (`low / med / high`)**, and a **Hard VETO safety gate**:
- **Zero Quality Loss**: Hard VETO forces `full-spec / high` on security, auth, billing, DB, concurrency, or irreversible changes regardless of total score.
- **Retry-Loop Economics**: If 1-shot success confidence on a lower tier is `<85%`, it bumps up 1 tier—because 3 failed cheap turns cost more than 1 clean shot.
- **Tiny Turn-1 Footprint**: Strictly capped **4-line global rule** (`EN <620B / ~140 tok`, `KO <700B / ~180 tok`, skill Turn-1 header `~35 tok`, enforced by unit tests), outputting a single clean zero-paren line with a ≤5-word reason; the full matrix and trap cases live in an on-demand Agent Skill (`SKILL.md`).
- **1-Command Clean Uninstall**: Remove the footer in seconds once your intuition is calibrated after 1–2 weeks.

---

## Quick Install

### One-line install (macOS / Linux)

Auto-detects installed agent directories (`~/.claude`, `~/.codex`, `~/.gemini`), backs up existing rule files, inserts a scoped `<!-- spec-hint:start -->` block **tailored to each agent's native models** (`Haiku/Sonnet/Opus`, `GPT-5-mini/GPT-5/GPT-5-pro`, `Flash/Flash-High/Pro`), and installs the `spec-hint` skill:

```bash
# English
curl -fsSL https://raw.githubusercontent.com/epoko77-ai/spec-hint/main/install.sh | bash

# Korean
curl -fsSL https://raw.githubusercontent.com/epoko77-ai/spec-hint/main/install.sh | bash -s -- --lang ko
```

### Local clone & options

```bash
git clone https://github.com/epoko77-ai/spec-hint.git
cd spec-hint

./install.sh --dry-run --lang en           # preview changes without writing
./install.sh --lang en --agents auto       # install for detected agents
./install.sh --lang ko --agents all        # install for claude, codex, and agy
./install.sh --status                      # check rule & skill installation status
```

### Copy-paste fallback (Cursor, Windsurf, ChatGPT, Claude Web)

Paste [rules/spec-hint.en.md](rules/spec-hint.en.md) (or [rules/spec-hint.ko.md](rules/spec-hint.ko.md)) into:
- **Cursor / Windsurf**: Settings → **User Rules**
- **ChatGPT / Claude Web**: **Custom Instructions** / **Preferences**

### Uninstall anytime

```bash
curl -fsSL https://raw.githubusercontent.com/epoko77-ai/spec-hint/main/uninstall.sh | bash
# Or keep the skill and remove only the footer rule:
./uninstall.sh --rule-only
```

---

## DSRA 0–8 Rubric & 3-Tier Routing

Every task is scored `0–2` across four axes (**maximum 8 points**):

| Axis | `0` (Minimal) | `1` (Moderate) | `2` (High / Critical) |
| :--- | :--- | :--- | :--- |
| **D — Depth** | 1-step lookup or mechanical edit | 2–3 step scoped implementation | Root-cause tracing or architecture trade-offs |
| **S — Scope** | Isolated single file / snippet | 2–3 files or caller/test checks | Shared interface, cross-module, heavy context |
| **R — Risk** | Obvious error; 1-sec rollback | Caught by compiler or unit tests | Silent bug, security, auth, billing, DB, irreversible |
| **A — Ambiguity** | Exact spec & paths given | Minor local conventions open | Open-ended design & edge-case definition |

### 3-Tier Thresholds + Hard VETO
- **`0–2 / 8`** (every axis ≤ 1) → **`lightweight / low`** *(Haiku / mini / Flash)*
- **`3–4 / 8`** (no VETO) → **`standard / med`** *(Sonnet / standard / Flash-High)*
- **`5–8 / 8` OR Hard VETO** → **`full-spec / high`** *(Opus / pro / Pro)*
- **Uncertain** → **`keep current — borderline`**
- **Hard VETO**: **`R=2`** (security, auth, billing, DB, irreversible external state) or **concurrency / unknown-root-cause bugs** force `full-spec / high` regardless of score sum.

---

## Trap Cases (Why Length ≠ Difficulty)

| Task | Naive Guess | DSRA Score | Actual Verdict |
| :--- | :--- | :--- | :--- |
| *Fix 1-line `WHERE` in `billing_cleanup.sql`* | Looks tiny → `low` | `4/8 D1S0R2A1` · **`VETO`** | **`high`** |
| *Convert 500-line JSON to sorted YAML* | Looks huge → `high` | `0/8 D0S0R0A0` | **`low`** |
| *Change 1 arg in shared `auth.ts` (18 callers)* | Looks 1-file → `low` | `6/8 D1S2R2A1` · **`VETO`** | **`high`** |
| *Add unit tests for fixed `formatInvoice()`* | Unclear | `4/8 D1S1R1A1` | **`med`** |

See [references/criteria.md](references/criteria.md) for the complete platform tier table and anti-patterns.

---

## How It Works

- **Passive Global Rule + Active Skill**: Skills (`SKILL.md`) load only when triggered, so the 4-line scoring footer lives in your global rule (`CLAUDE.md` / `AGENTS.md` / `GEMINI.md`), while detailed criteria and pre-task audits live in the on-demand skill.
- **Prompt Cache Safety**: Never swap models mid-session (it breaks the prompt cache prefix). Use the DSRA footer to choose the right tier when opening your **next fresh session** on similar work.

### Using the Skill On-Demand
- *"Check spec-hint DSRA score before we start: what tier does this migration need?"*
- *"Review my recent tasks with spec-hint and summarize my low/med/high presets."*
- *"Turn off the spec-hint footer"* (`./uninstall.sh --rule-only`)

---

## Safety & Rollback

- **Marker-scoped edits**: Only touches content between `<!-- spec-hint:start -->` and `<!-- spec-hint:end -->`. Existing rules are preserved verbatim.
- **Automatic backups**: Creates `<rule_file>.spec-hint.bak.<timestamp>` before modifying any existing rule file (skip with `--no-backup`).
- **Symlink protection**: Never overwrites or deletes the target of a symlinked skill directory.
- **Re-run safe**: Repeated runs or `--lang ko` ↔ `--lang en` switches update the single marker block in-place.

---

## Related

- [context-hygiene](https://github.com/epoko77-ai/context-hygiene) — Audit Turn-1 context bloat and prompt cache reads across Claude Code, Codex CLI, and Antigravity (`agy`) with zero model downgrades.

## License

MIT — see [LICENSE](LICENSE).

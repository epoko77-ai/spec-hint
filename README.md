# spec-hint

> **Ultra-lightweight (~160 tok) global rule + Agent Skill for 2D `Model Size × Reasoning Effort` routing on every AI reply**

**English** · [한국어](README.ko.md)

[![Turn-1: ~160 tok](https://img.shields.io/badge/Turn--1-~160_tok-10B981.svg)](#how-it-works)
[![2D: Model x Effort](https://img.shields.io/badge/2D-Model_%C3%97_Effort-F59E0B.svg)](#2d-routing-model-size--reasoning-effort)
[![Catalog: 2026-12](https://img.shields.io/badge/catalog-2026--12-6366F1.svg)](#2026-12-platform-model-catalog-modelsjson)
[![License: MIT](https://img.shields.io/badge/License-MIT-yellow.svg)](LICENSE)

<p align="center">
  <img src="assets/demo.gif" alt="spec-hint 18s 2D demo" width="840" />
  <br />
  <sub>18s demo · 1-line install, 2D Model × Effort routing, and Hard VETO trap-case protection</sub>
</p>

```text
# Antigravity / agy (Hydrogen · Neon · Carbon)
[Spec Hint: Hydrogen · low · D0S1R0A0 — single-file typo]
[Spec Hint: Carbon · medium · D1S2R1A2 — cross-module design]

# Codex CLI (GPT-6 Luna · GPT-6.2 Sol · GPT-6.2 Astra)
[Spec Hint: GPT-6.2 Sol · high · D2S1R1A0 — tricky local bug]

# Claude Code (Haiku 5.5 · Sonnet 5.5 · Opus 5.5)
[Spec Hint: Opus 5.5 · xhigh · D2S2R2A1 · VETO — auth race fix]
[Spec Hint: keep current · D1S1R1A0 — borderline]
```

---

## Why 2D (`Model Size × Reasoning Effort`)?

Model selection is **not 1-dimensional**. Modern coding platforms let you choose both **which model tier** you run and **how hard it thinks (`low / medium / high / xhigh`)**:
- **Wide context, simple reasoning** (`D0S2R0A1`): Run a **Workhorse** model at **`low`** effort—avoid overthinking latency.
- **Narrow scope, tricky logic** (`D2S1R1A0`): Run a **Workhorse** model at **`high`** effort—get deep reasoning without paying Heavy-model cost.
- **Security, billing, DB, or race bugs** (`VETO`): Escalate to **Heavy** (and **`xhigh`** when `D=2 + VETO`)—never risk silent corruption.
- **Zero-rotting catalog**: All model names live in one file, [models.json](models.json), injected per agent at install time. When new models ship, update `models.json` once.

---

## Quick Install

### One-line install (macOS / Linux)

Auto-detects `~/.claude` (or `~/CLAUDE.md`), `~/.codex`, and `~/.gemini`, creates a timestamped backup, injects each agent's native 2026-12 model list from [models.json](models.json), and installs the `spec-hint` skill:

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

Paste [rules/spec-hint.en.md](rules/spec-hint.en.md) (or [rules/spec-hint.ko.md](rules/spec-hint.ko.md)) into Settings → **User Rules** / **Custom Instructions**.

### Uninstall anytime

```bash
curl -fsSL https://raw.githubusercontent.com/epoko77-ai/spec-hint/main/uninstall.sh | bash
# Or keep the skill and remove only the footer rule:
./uninstall.sh --rule-only
```

---

## 2D Routing: `Model Size × Reasoning Effort`

Score each task `0–2` on four axes (**D**epth, **S**cope, **R**isk, **A**mbiguity):

| Dimension | Inputs | Mapping |
| :--- | :--- | :--- |
| **Model Tier** | `S + R + A` (`0–6`) + `VETO` | `0–1` → **Light** · `2–4` → **Workhorse** · `5–6` or **VETO** → **Heavy** |
| **Reasoning Effort** | `D` (`0–2`) + `VETO` | `0` → `low` · `1` → `medium` · `2` → `high` · `2 + VETO` → `xhigh` |
| **Retry-Loop Guard** | 1-shot confidence `< 85%` | Bump +1 step (1 clean shot costs less than 3 cheap retries) |
| **Hard VETO** | `R=2` or race/unknown bug | Forces **Heavy** regardless of sum; `D=2 + VETO` escalates to `xhigh` |

---

## 2026-12 Platform Model Catalog (`models.json`)

| Platform | Light (`S+R+A: 0–1`) | Workhorse (`S+R+A: 2–4`) | Heavy (`S+R+A: 5–6` / `VETO`) | Effort Scale |
| :--- | :--- | :--- | :--- | :--- |
| **Claude Code** | **Haiku 5.5** *(fast · effort-capable)* | **Sonnet 5.5** *(everyday all-rounder)* | **Opus 5.5** *(deep architecture & refactors)* | `low · medium · high · xhigh` |
| **Codex CLI** | **GPT-6 Luna** *(high-volume fast)* | **GPT-6.2 Sol** *(workhorse · ~1/5 Astra cost)* | **GPT-6.2 Astra** *(flagship cyber/coding)* | `low · medium · high · xhigh` |
| **Antigravity (`agy`)** | **Hydrogen** *(rapid everyday execution)* | **Neon** *(Carbon-distilled workhorse)* | **Carbon** *(flagship heavy research)* | `low · medium · high · xhigh` |

---

## Trap Cases (Length ≠ Difficulty)

| Task | Naive Guess | 2D DSRA | Verdict |
| :--- | :--- | :--- | :--- |
| *Fix 1-line `WHERE` in `billing_cleanup.sql`* | Light + `low` | `D1S0R2A1` · **`VETO`** | **`Heavy · medium`** |
| *Convert 500-line JSON to sorted YAML* | Heavy + `high` | `D0S0R0A0` | **`Light · low`** |
| *Fix subtle pagination bug in `parser.ts`* | Needs Heavy? | `D2S1R1A0` | **`Workhorse · high`** |
| *Auth token refresh race across 4 services* | Standard fix? | `D2S2R2A1` · **`VETO`** | **`Heavy · xhigh`** |

See [references/criteria.md](references/criteria.md) for detailed axis definitions and anti-patterns.

---

## How It Works

- **Tiny Turn-1 Footprint**: Strictly capped **4-line global rule** (`EN <680B`, `KO <760B`, skill Turn-1 header `<350B`, enforced by unit tests), outputting 1 clean zero-paren line (`≤5`-word reason); the full catalog and pre-task audit live in `SKILL.md`.
- **Prompt Cache Safety**: Never swap models mid-session—use the footer to pick the preset for your **next fresh session**.
- **Safety & Rollback**: Marker-scoped (`<!-- spec-hint:start/end -->`), automatic backups, symlink-safe, and idempotent.

## Related

- [context-hygiene](https://github.com/epoko77-ai/context-hygiene) — Audit Turn-1 context bloat and prompt cache reads across Claude Code, Codex CLI, and Antigravity (`agy`).

## License

MIT — see [LICENSE](LICENSE).

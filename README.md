# spec-hint

> **Ultra-lightweight (~110-130 tok) global rule + Agent Skill that appends a 1-line model & reasoning-effort recommendation to every AI reply**

**English** · [한국어](README.ko.md)

[![Turn-1: ~110 tok](https://img.shields.io/badge/Turn--1-~110_tok-10B981.svg)](#how-it-works)
[![Agents: Claude · Codex · agy](https://img.shields.io/badge/agents-Claude%20%C2%B7%20Codex%20%C2%B7%20agy-6366F1.svg)](#quick-install)
[![License: MIT](https://img.shields.io/badge/License-MIT-yellow.svg)](LICENSE)

<p align="center">
  <img src="assets/demo.gif" alt="spec-hint 15s demo" width="840" />
  <br />
  <sub>15s demo · 1-line install, 4-axis task routing, and next-session calibration</sub>
</p>

```text
[Spec Hint: lightweight(Haiku) / low — simple formatting and single-file summary]
[Spec Hint: full-spec(Opus) / high — cross-module dependency analysis and root-cause debugging]
[Spec Hint: keep current — borderline]
```

---

## Why `spec-hint`?

When using AI coding assistants, it is easy to burn top-tier quota on trivial lookups—or worse, downgrade to a fast model on architecture or debugging and waste turns in retry loops.

`spec-hint` acts as **training wheels for model selection**:
- **Zero Quality Loss**: Never skips verification, cuts reasoning, or drops details on hard tasks.
- **Tiny Turn-1 Footprint**: Only **3 bullet points (~110–130 tokens)** in your global rule.
- **Hybrid Design**: Uses a **passive global rule** for the always-on 1-line footer, paired with an **active Agent Skill (`SKILL.md`)** loaded only on demand for pre-task spec audits and toggling.
- **1-Command Clean Uninstall**: Remove the footer in seconds once your intuition is calibrated after 1–2 weeks.

---

## Quick Install

### One-line install (macOS / Linux)

Auto-detects installed agent directories (`~/.claude`, `~/.codex`, `~/.gemini`), backs up existing rule files, and inserts a scoped `<!-- spec-hint:start -->` block plus the `spec-hint` skill:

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

## How It Works

### 1. Passive Global Rule vs. Active Skill
- **Agent Skills (`SKILL.md`)** use progressive disclosure—the model only reads them when explicitly triggered. A pure skill alone will not appear at the bottom of every reply.
- **Global Rules (`CLAUDE.md`, `AGENTS.md`, `GEMINI.md`)** load into every conversation automatically.
- `spec-hint` puts the **3-line post-task footer rule** in your global rule (~110–130 tokens) and keeps the **4-axis rubric, platform tier table, and pre-task audit workflow** inside `SKILL.md` + `references/criteria.md` so you pay zero Turn-1 bloat for reference docs.

### 2. Calibration Loop & Prompt Cache Safety
At the end of each non-chitchat task, the model evaluates the task it just completed and appends ~20 tokens (`[Spec Hint: ...]`).
- Observe the pattern for 1–2 weeks to build accurate intuition for your own workload.
- **Do not swap models mid-session** unless stuck—changing models or rules mid-conversation invalidates the prompt cache prefix. Use the hint to pick the right tier when opening your **next fresh session**.

---

## The 4-Axis Decision Rubric

| Axis | `lightweight / low` | `full-spec / high` |
| :--- | :--- | :--- |
| **1. Reasoning depth** | Direct 1–2 step answer | Multi-step hypotheses, trade-offs, root-cause tracing |
| **2. Context scope** | Single file or short snippet | Cross-module dependencies, multi-file edits |
| **3. Failure cost** | Obvious mistakes, cheap to fix | Silent bugs, security/data/billing risk, costly rework |
| **4. Requirement clarity** | Explicit, mechanical execution | Ambiguous goal requiring architecture or judgment |

- **Any axis high** → `full-spec / high`
- **All four light** → `lightweight / low`
- **Mixed or uncertain** → `keep current — borderline`

See [references/criteria.md](references/criteria.md) for concrete task examples and platform-specific model tier names (Claude Code, Codex CLI, Antigravity, Cursor, Web).

---

## Using the Skill On-Demand

Once installed, ask your agent naturally:
- *"Check spec-hint before we start: what tier does this refactoring need?"* (runs a pre-task 4-axis audit)
- *"Customize spec-hint to use 3 tiers (low / medium / high)"*
- *"Turn off the spec-hint footer"* (runs `./uninstall.sh --rule-only`)

---

## Safety & Rollback

- **Marker-scoped edits**: Only touches content between `<!-- spec-hint:start -->` and `<!-- spec-hint:end -->`. Your existing rules are never overwritten or reformatted.
- **Automatic backups**: Creates `<rule_file>.spec-hint.bak.<timestamp>` before modifying any existing rule file (skip with `--no-backup`).
- **Symlink protection**: Never overwrites or deletes the target of a symlinked skill directory.
- **Re-run safe**: Running `install.sh` repeatedly or switching languages (`--lang ko` ↔ `--lang en`) updates the single marker block in-place.

---

## Related

- [context-hygiene](https://github.com/epoko77-ai/context-hygiene) — Audit Turn-1 context bloat and prompt cache reads across Claude Code, Codex CLI, and Antigravity (`agy`) with zero model downgrades.

## License

MIT — see [LICENSE](LICENSE).

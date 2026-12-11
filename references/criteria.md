# 2D DSRA Criteria, 2026-12 Model Catalog & Trap Cases (v0.3.0)

## 1. The DSRA 0–2 × 4 Rubric

Score each axis from `0` to `2` (total `0–8`):

| Axis | `0` (Minimal) | `1` (Moderate) | `2` (High / Critical) |
| :--- | :--- | :--- | :--- |
| **D — Depth** *(Reasoning & tracing)* | 1-step lookup or mechanical transform | 2–3 step scoped work inside known patterns | Multi-hypothesis root-cause tracing or architecture trade-offs |
| **S — Scope** *(Blast radius & coupling)* | Isolated single file or short snippet | 2–3 files, or caller/test verification required | Shared interface, cross-module coupling, or heavy long context |
| **R — Risk** *(Failure cost × irreversibility)* | Mistakes are immediately visible; 1-sec rollback | Caught reliably by compiler, linter, or unit tests | Silent corruption, security, auth, billing, DB, or external state change |
| **A — Ambiguity** *(Spec clarity)* | Exact inputs, outputs, and file paths specified | Minor conventions or local choices left open | Open-ended goal requiring structure and edge-case design |

---

## 2. 2D Routing: `Model Size × Reasoning Effort`

Separating **Model Size** (`S + R + A`) from **Reasoning Effort** (`D`) avoids both overthinking simple wide tasks and burning Heavy-model quota on narrow algorithmic puzzles.

| Dimension | Inputs | Mapping |
| :--- | :--- | :--- |
| **Model Tier** | `S + R + A` (`0–6`) + VETO | `0–1` → **Light** · `2–4` → **Workhorse** · `5–6` or **VETO** → **Heavy** |
| **Reasoning Effort** | `D` (`0–2`) + VETO | `0` → `low` · `1` → `medium` · `2` → `high` · `2 + VETO` → `xhigh` |
| **Safety Fallback** | Uncertain / hidden coupling | `keep current — borderline` |

### Hard VETO & Retry-Loop Guard
- **`VETO`**: `R=2` (security, auth, billing, DB migration, destructive/irreversible external state) or concurrency/race/unknown-root-cause bugs **force Heavy model**, and **`D=2 + VETO` escalates effort to `xhigh`**.
- **Retry-Loop Guard**: If 1-shot success confidence is `< 85%`, bump +1 step (1 clean shot beats 3 cheap retry turns).

### Why 2D Beats Single-Axis Tiers
- *Workhorse + `low`* (`D0S2R0A1`): Wide multi-file summary without overthinking latency.
- *Workhorse + `high`* (`D2S1R1A0`): Tricky local algorithm/off-by-one bug where reasoning depth matters more than Heavy model context.
- *Heavy + `medium`* (`D1S2R1A2`): Cross-module structural design needing flagship breadth without `xhigh` latency.
- *Heavy + `xhigh` · `VETO`* (`D2S2R2A1`): Auth/billing concurrency bug where missed edge cases are costly.

---

## 3. 2026-12 Platform Model Catalog (`models.json`)

Edit [models.json](../models.json) as the single source of truth when platforms ship new models:

| Platform | Light (`S+R+A: 0–1`) | Workhorse (`S+R+A: 2–4`) | Heavy (`S+R+A: 5–6` / `VETO`) | Effort Levels |
| :--- | :--- | :--- | :--- | :--- |
| **Claude Code** | **Haiku 5.5** *(fast sub-agent / effort-capable)* | **Sonnet 5.5** *(everyday coding all-rounder)* | **Opus 5.5** *(deep architecture & refactors)* | `low · medium · high · xhigh` *(+max)* |
| **Codex CLI** | **GPT-6 Luna** *(high-volume fast routing)* | **GPT-6.2 Sol** *(workhorse, ~1/5 Astra cost)* | **GPT-6.2 Astra** *(flagship cyber/complex coding)* | `low · medium · high · xhigh` *(+max)* |
| **Antigravity (`agy`)** | **Hydrogen** *(rapid everyday execution)* | **Neon** *(Carbon-distilled high-efficiency workhorse)* | **Carbon** *(flagship heavy research & long-horizon)* | `low · medium · high · xhigh` |

---

## 4. Trap Cases (Length ≠ Difficulty)

| Task | Naive Guess | 2D DSRA Breakdown | Actual Verdict |
| :--- | :--- | :--- | :--- |
| *Fix 1-line `WHERE` in `billing_cleanup.sql`* | Looks tiny → Light + `low` | `D1S0R2A1` · **`VETO`** | **`Heavy` · `medium`** *(e.g. `Opus 5.5 · medium`)* |
| *Convert 500-line JSON config to sorted YAML* | Looks huge → Heavy + `high` | `D0S0R0A0` | **`Light` · `low`** *(e.g. `Hydrogen · low`)* |
| *Fix subtle local pagination bug in `parser.ts`* | Needs Heavy model? | `D2S1R1A0` | **`Workhorse` · `high`** *(e.g. `GPT-6.2 Sol · high`)* |
| *Auth token refresh race across 4 services* | Standard bugfix? | `D2S2R2A1` · **`VETO`** | **`Heavy` · `xhigh`** *(e.g. `Opus 5.5 · xhigh`)* |

---

## 5. Prompt Cache Protection

Never swap models or rules mid-session (it breaks the active prompt cache prefix). Use the 1-line hint when opening your **next fresh session** on similar work, and run `./uninstall.sh --rule-only` once calibrated after 1–2 weeks.

# DSRA 0–8 Decision Criteria, 3-Tier Routing & Trap Cases (v0.2)

## 1. The DSRA 0–8 Quantitative Rubric

Score each axis from `0` to `2` (maximum total: `8`):

| Axis | `0` (Minimal) | `1` (Moderate) | `2` (High / Critical) |
| :--- | :--- | :--- | :--- |
| **D — Depth** *(Reasoning & tracing)* | 1-step direct lookup or mechanical transform | 2–3 step scoped implementation inside known patterns | Multi-hypothesis root-cause tracing or architecture trade-offs |
| **S — Scope** *(Blast radius & coupling)* | Isolated single file or short snippet | 2–3 files, or caller/test verification required | Shared interface, cross-module coupling, or heavy long context |
| **R — Risk** *(Failure cost × irreversibility)* | Mistakes are immediately visible; 1-sec rollback | Caught reliably by compiler, linter, or unit tests | Silent corruption, security, auth, billing, DB, or external state change |
| **A — Ambiguity** *(Spec clarity)* | Exact inputs, outputs, and file paths specified | Minor conventions or local choices left open | Open-ended goal requiring structure and edge-case design |

---

## 2. 3-Tier Routing + Hard VETO

| Total Score / Condition | Tier | Output Label |
| :--- | :--- | :--- |
| **`0–2 / 8`** (and every axis ≤ 1) | **Tier 1 (`low`)** | `lightweight(<model>) / low` |
| **`3–4 / 8`** (no Hard VETO) | **Tier 2 (`med`)** | `standard(<model>) / med` |
| **`5–8 / 8`** OR **Hard VETO** | **Tier 3 (`high`)** | `full-spec(<model>) / high` |
| Mixed / hidden coupling suspected | **Safety fallback** | `keep current — borderline` |

### Hard VETO Rules (Force `full-spec / high` Regardless of Sum)
- **`VETO:R2`**: Any task touching **security, auth, billing, DB migrations, destructive/irreversible ops, or external production state**, even if it looks like a 1-line edit.
- **`VETO:bug`**: Concurrency/race conditions, flaky timing issues, or unknown-root-cause debugging.
- **Any single axis = 2 with score ≥ 3**: Never route to `low`.

### Retry-Loop Economics
A cheap model that misses on turn 1 and needs 3 correction turns burns **more total tokens and wall-clock time** than running a higher tier once cleanly. Whenever 1-shot success confidence on a lower tier is **< 85%**, bump up 1 tier.

---

## 3. Trap Cases (Why Length ≠ Difficulty)

| Task | Naive Guess | DSRA Breakdown | Actual Verdict |
| :--- | :--- | :--- | :--- |
| *"Fix 1-line `WHERE` clause in `billing_cleanup.sql`"* | Looks tiny → `low` | `D1 · S0 · R2 · A1 = 4/8` (**`VETO:R2`**) | **`full-spec / high`** (irreversible data/billing risk) |
| *"Convert 500-line JSON config to sorted YAML"* | Looks huge → `high` | `D0 · S0 · R0 · A0 = 0/8` | **`lightweight / low`** (mechanical + instant diff check) |
| *"Change 1 parameter in shared `auth.ts`"* | Looks 1-file → `low` | `D1 · S2 · R2 · A1 = 6/8` (**`VETO:R2`**) | **`full-spec / high`** (breaks 18 callers + auth flow) |
| *"Add unit tests for `formatInvoice()` (spec fixed)"* | Unclear | `D1 · S1 · R1 · A1 = 4/8` | **`standard / med`** (ideal Tier 2 sweet spot) |

---

## 4. Platform 3-Tier Model Reference

| Platform | Tier 1: `lightweight / low` | Tier 2: `standard / med` | Tier 3: `full-spec / high` |
| :--- | :--- | :--- | :--- |
| **Claude Code** | Claude Haiku | Claude Sonnet | Claude Opus |
| **Codex CLI** | mini / low effort | standard / medium effort | pro / high effort |
| **Antigravity (`agy`)** | Gemini Flash | Gemini Flash (High) | Gemini Pro / Neon (High) |
| **Cursor** | Fast / mini tier | Standard tier | Max / top reasoning tier |
| **ChatGPT / Claude Web** | Fast / Haiku / mini | Standard / Sonnet | Thinking / Pro / Opus |

---

## 5. Prompt Cache Protection & Anti-Patterns

- **Next fresh session only**: Switching models, rules, or tools mid-session breaks the active prompt cache prefix. Use the DSRA hint to pick the preset for your **next fresh session** on similar work.
- **Do not gamify downgrades**: Never lower effort to chase `low` tags on verification-heavy tasks.
- **Remove when calibrated**: After 1–2 weeks, once DSRA intuition becomes second nature, run `./uninstall.sh --rule-only` to drop the footer cleanly.

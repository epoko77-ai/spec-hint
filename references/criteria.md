# DSRA 0–8 Decision Criteria, 3-Tier Routing & Trap Cases (v0.2.2)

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

| Total Score / Condition | Tier | Output Format (No Inner Parens, Reason ≤ 5 words / 15자) |
| :--- | :--- | :--- |
| **`0–2 / 8`** (and every axis ≤ 1) | **Tier 1 (`low`)** | `[Spec Hint: low · Haiku · 1/8 D0S1R0A0 — typo & format]` |
| **`3–4 / 8`** (no Hard VETO) | **Tier 2 (`med`)** | `[Spec Hint: med · Sonnet · 4/8 D1S1R1A1 — scoped tests]` |
| **`5–8 / 8`** OR **Hard VETO** | **Tier 3 (`high`)** | `[Spec Hint: high · Opus · 4/8 D1S0R2A1 · VETO — billing SQL]` |
| Mixed / hidden coupling suspected | **Safety fallback** | `[Spec Hint: keep current · 3/8 — borderline]` |

### Hard VETO Rules (Force `high` Regardless of Sum)
- **`VETO`**: Any task touching **security, auth, billing, DB migrations, destructive/irreversible ops, or external production state**, or **concurrency / race / unknown-root-cause debugging**, even if it looks like a 1-line edit.
- **Any single axis = 2 with score ≥ 3**: Never route to `low`.

### Retry-Loop Economics
A cheap model that misses on turn 1 and needs 3 correction turns burns **more total tokens and wall-clock time** than running a higher tier once cleanly. Whenever 1-shot success confidence on a lower tier is **< 85%**, bump up 1 tier.

---

## 3. Trap Cases (Why Length ≠ Difficulty)

| Task | Naive Guess | DSRA Breakdown | Actual Verdict |
| :--- | :--- | :--- | :--- |
| *"Fix 1-line `WHERE` clause in `billing_cleanup.sql`"* | Looks tiny → `low` | `4/8 D1S0R2A1 · VETO` | **`high`** (irreversible data/billing risk) |
| *"Convert 500-line JSON config to sorted YAML"* | Looks huge → `high` | `0/8 D0S0R0A0` | **`low`** (mechanical + instant diff check) |
| *"Change 1 parameter in shared `auth.ts`"* | Looks 1-file → `low` | `6/8 D1S2R2A1 · VETO` | **`high`** (breaks 18 callers + auth flow) |
| *"Add unit tests for `formatInvoice()` (spec fixed)"* | Unclear | `4/8 D1S1R1A1` | **`med`** (ideal Tier 2 sweet spot) |

---

## 4. Platform 3-Tier Model Reference (Strictly Native Per Agent)

Always use **only** the model names native to the current platform—never recommend another vendor's model (e.g., never mention `Opus` in Antigravity or `Flash` in Claude Code):

| Platform | Tier 1: `low` / `경량` | Tier 2: `med` / `중간` | Tier 3: `high` / `풀스펙` |
| :--- | :--- | :--- | :--- |
| **Claude Code** | `Haiku` | `Sonnet` | `Opus` |
| **Codex CLI** | `GPT-5-mini` | `GPT-5` | `GPT-5-pro` |
| **Antigravity (`agy`)** | `Flash` | `Flash-High` | `Pro` |
| **Cursor** | `Fast` | `Standard` | `Max` |
| **ChatGPT / Claude Web** | `Fast` | `Standard` | `Thinking` |

---

## 5. Prompt Cache Protection & Anti-Patterns

- **Next fresh session only**: Switching models, rules, or tools mid-session breaks the active prompt cache prefix. Use the DSRA hint to pick the preset for your **next fresh session** on similar work.
- **Do not gamify downgrades**: Never lower effort to chase `low` tags on verification-heavy tasks.
- **Remove when calibrated**: After 1–2 weeks, once DSRA intuition becomes second nature, run `./uninstall.sh --rule-only` to drop the footer cleanly.

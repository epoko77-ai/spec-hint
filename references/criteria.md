# Spec Hint Decision Criteria & Platform Tiers

## 1. The 4-Axis Decision Rubric

Evaluate every task across four axes before choosing or recommending a model tier:

| Axis | `lightweight / low` | `full-spec / high` |
| :--- | :--- | :--- |
| **1. Reasoning depth** | Direct 1-2 step answer; little ambiguity | Multi-step hypotheses, trade-off analysis, root-cause tracing |
| **2. Context scope** | Single file or short snippet | Cross-module dependencies, large codebase, multi-file edits |
| **3. Failure cost** | Mistakes are obvious and cheap to fix | Silent bugs, security/data/billing risk, costly rework |
| **4. Requirement clarity** | Explicit instruction; mechanical execution | Underspecified goal requiring design or judgment |

**Rule of thumb**:
- If **any** axis is strongly `full-spec / high` -> **`full-spec / high`** (never compromise quality).
- If **all four** axes are clearly light -> **`lightweight / low`**.
- If mixed, uncertain, or hidden edge cases seem plausible -> **`keep current — borderline`**.

---

## 2. Concrete Task Examples

### `lightweight / low`
- Typo fixes, wording tweaks, short translations, format conversion (JSON/YAML/CSV)
- Single-file read/lookup, git status/log checks, short commit messages or release notes
- Trivial 1-2 line config updates with obvious verification

### Optional `mid / medium` (if using 3-tier customization)
- Implementing a feature whose architecture and interfaces are already decided
- Adding straightforward unit tests for an existing single module
- Scoped single-file refactoring with clear input/output behavior

### `full-spec / high`
- System architecture, feature planning, API/schema design, trade-off decisions
- Root-cause debugging of flaky, concurrency, performance, or unfamiliar bugs
- Multi-module refactors, database migrations, auth/security/payment changes
- Thorough code reviews or verification where missed edge cases are costly

### `keep current — borderline`
- Tasks that look short on the surface but touch unfamiliar code or subtle invariants
- Mixed requests combining simple formatting with a design or debugging question

---

## 3. Platform Model Tier Reference

Use the model names native to the user's current platform in the 1-line note:

| Platform | Lightweight (`low`) | Mid (`medium`, optional) | Full-Spec (`high`) |
| :--- | :--- | :--- | :--- |
| **Claude Code** | Claude Haiku | Claude Sonnet | Claude Opus |
| **Codex CLI** | mini / low effort | standard / medium effort | pro / high effort |
| **Antigravity (`agy`)** | Gemini Flash | Gemini Flash (High) / Pro | Gemini Pro / Neon (High) |
| **Cursor** | Fast / mini tier | Standard tier | Max / top reasoning tier |
| **ChatGPT / Claude Web** | Fast / Haiku / mini | Standard / Sonnet | Thinking / Pro / Opus |

---

## 4. Why Next-Session Only (Prompt Cache Protection)

Switching models, system prompts, rules, or tools **mid-session** invalidates the active prompt cache prefix and can cause a large uncached re-read on the next turn. Treat the 1-line hint as a **calibration signal for your next fresh session** when starting a similar kind of task—do not swap models mid-flight unless stuck.

---

## 5. Anti-Patterns to Avoid

- **Downgrading debugging or reviews to save tokens**: Wrong diagnoses cause retry loops that burn far more tokens than starting on `full-spec / high`.
- **Forcing a label when uncertain**: Use `keep current — borderline` whenever edge cases might hide behind a seemingly small request.
- **Keeping the footer forever if it feels noisy**: `spec-hint` is designed as training wheels. Once your intuition settles after 1-2 weeks, run `./uninstall.sh --rule-only` (or `./uninstall.sh`) to disable the footer cleanly.

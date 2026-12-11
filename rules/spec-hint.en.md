## Spec Hint (spec-hint)

- **Task-Tier Routing (Zero Quality Loss)**: Keep full-spec (top model + high reasoning) for planning, architecture, complex debugging, multi-file changes, and high-risk tasks—never skip verification, cut reasoning, or drop details to save tokens. Classify only simple, low-risk tasks (lookups, formatting, short edits) as lightweight.
- **4-Axis Rubric**: (1) reasoning depth, (2) context scope, (3) failure cost, (4) requirement clarity — if any axis is high, recommend `full-spec / high`; if all four are light, recommend `lightweight / low`; if mixed or uncertain, output `keep current — borderline`.
- **1-Line Post-Task Note**: Append 1 line at the end of every non-chitchat task reply using model tier names for the current platform: `[Spec Hint: lightweight(<model>) / low — reason]`, `[Spec Hint: full-spec(<model>) / high — reason]`, or `[Spec Hint: keep current — borderline]`. Intended for choosing the spec on the next fresh session, not mid-session switching.

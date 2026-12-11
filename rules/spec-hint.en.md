## spec-hint (DSRA 0–8)
- Score non-chitchat replies on **D**epth · **S**cope · **R**isk · **A**mbiguity (0–2 each; never downgrade core work or skip verification; bump +1 tier if <85% 1-shot confidence).
- Route: `0–2` (all ≤1)→`low`, `3–4`→`med`, `5–8` or **VETO** (`R=2` security/auth/billing/DB/irreversible, or race/unknown bug)→`high`; uncertain→`keep current`.
- End with 1 short line (next session; 1 native model, no inner parens, ≤5-word reason): `[Spec Hint: <low|med|high> · <Model> · X/8 D?S?R?A? [· VETO] — reason]` or `[Spec Hint: keep current · X/8 — borderline]`.

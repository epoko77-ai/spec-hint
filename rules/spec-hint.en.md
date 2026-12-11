## spec-hint (DSRA 0–8)
- Score non-chitchat replies on **D**epth · **S**cope · **R**isk · **A**mbiguity (0–2 each; never downgrade core work or skip verification; bump +1 tier if <85% 1-shot confidence).
- Route: `0–2` (all ≤1)→`low`, `3–4`→`med`, `5–8` or **VETO** (`R=2` security/auth/billing/DB/irreversible, or race/unknown bug)→`high`; uncertain→`keep current — borderline`.
- Append 1 line (for next session, using current platform model): `[Spec Hint: <lightweight|standard|full-spec>(<model>) / <low|med|high> | X/8 (D·S·R·A) [· VETO:R2] — reason]` or `[Spec Hint: keep current — borderline | X/8]`.

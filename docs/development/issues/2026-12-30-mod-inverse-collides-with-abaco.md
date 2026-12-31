# `mod_inverse` collides with abaco's, which keeps kiran's `world` from its `audio`

**Status:** repaired in 3.5.1, 2026-12-30: sankhya's is called `sankhya_mod_inverse(a, m, out)`. Nobody called the old name, so it is gone; kept, it would still collide. The three other names that its bundle shared, `f64_round_half_away` with abaco, `f64_approx_eq` and `EPSILON_F64` with hisab, have the prefix as well. `tests/tcyr/shared_names.tcyr` shows it.
**Placement:** `src/`, `mod_inverse`: line 7461 of `dist/sankhya.cyr`.
**Discovered:** 2026-12-28, compiling kiran's features in pairs (its plan, §2.2, row L9).
**Severity:** Medium: a game can't have both.
**Affects:** sankhya 3.5.0 with abaco 2.11.0, both also at `main`.
**Needed by:** kiran 2.0.0, phase 10 (`world` with `audio`).

## Summary

sankhya has `mod_inverse(a, m, out)` and abaco `mod_inverse(a, m)`. In a program with both, the second takes the place of the first, and calls with the other number of arguments are refused. dhvani stands on abaco, so every program with sound has it.

## What would do

A prefix, `sankhya_mod_inverse`, with the old name kept until the next major release, or dropped if nobody calls it. abaco could do the same; one of the two is enough.

Beside that, not urgent: a bundle without avatara. Its many different numbers keep `world` from `astronomy`, as a program may have 16,384 different float literals. The roadmap's 3.5.x has that already.

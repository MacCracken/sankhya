# 011 — Retire `rust-old/`; the Rust source stays at the `2.0.0` tag

**Status**: Accepted (v3.3.1); amended in 3.3.2, where accuracy, not the Rust, is the correctness bar
**Date**: 2026-11-20

## Context

From 3.0.0 to 3.3.0 the tree carried the Rust 2.0.0 crate in `rust-old/` as the port's reference.
It was never built or edited. Every file in it except `LINES_OF_RUST.txt`, a one-line count
(9857), is byte-identical to the crate at the repo root of the `2.0.0` tag: each has the same
git blob. Nothing outside it read it. No script, workflow, manifest, include or test opened a
file there; the only references were prose and provenance comments.

A parity audit on 2026-11-20 read the Rust and the Cyrius side by side:

- **API:** each of the 307 public items has a Cyrius counterpart. Most are ported directly.
  The others were changed on purpose by ADR-006 to ADR-010, or dropped by design: derives
  with no observable API, `#[non_exhaustive]`, `#[inline]`.
- **Tests:** each of the Rust crate's 418 `#[test]`s has an equivalent assertion: 263 in the
  module suites, 68 in `integration`, 87 in `adversarial`.
- **Data tables:** they match, apart from the ADR-008 corrections.

The audit also found what follows. Some of it needed doing before the copy left, because the
prose existed only in the Rust. The rest is recorded here, so what the Rust knew does not
depend on someone rereading it.

## Decision

**`rust-old/` leaves the tree.** The Rust source stays where it already was: git tag
`2.0.0`, with the crate at the repo root.

```sh
git show 2.0.0:src/<module>.rs     # also tests/, benches/, examples/, Cargo.toml
```

**The correctness bar (amended in 3.3.2):** accuracy against primary sources. The Rust set
the port's functional scope, and that scope is complete. Its values, messages and formats are
not a reference. The table below records where sankhya's behaviour differs from the Rust,
for anyone comparing the two; a difference is a bug only when the sources say so. (As
accepted in 3.3.1, this paragraph said that ported behaviour must match the Rust.)

**Done before retiring:**

- The Rust module docs were folded into the `src/<module>.cyr` headers: historical context,
  primary-source citations, and the meanings of enum variants and constants.
- The ten Rust examples were folded into `docs/guides/usage.md`. Every sample there is
  compiled and checked by `usage_examples.tcyr`.
- **Fixed:** `correlate` rounded the Julian year with the stdlib `f64_round`, which rounds
  halves to even, so the context year at an exact n.5 year differed from the Rust's
  `year.round()`. The new `f64_round_half_away` is Rust's `f64::round`
  (`sankhya_f64_round_half_away` from 3.5.1).
- **Restored tests:**
  - the `[0, 360)` range check on `precessional_age(f64::MAX / 2)`;
  - the lengths of `reciprocal(3)` and `reciprocal(4)`.
- CI now runs `tests/foundation.tcyr` and `tests/sankhya.tcyr`.

**Known divergences that no earlier ADR records.** Each is either accepted here or tracked on
the roadmap.

| Area | Rust 2.0.0 | sankhya | Status |
|------|-----------|---------|--------|
| `chinese_remainder` | Computes in u128, so it solves any system whose answer fits u64 | Until 3.3.1, returned None once the product of the moduli passed 2^62. From 3.3.1 it is exact up to a product of 2^128 − 1, as Rust's `checked_mul` allowed. An answer in 2^63..2^64 is None, because i64 cannot hold it | Fixed in 3.3.1 (roadmap #16); the i64 cap is accepted |
| `SankhyaError` | thiserror `Display` (`"invalid date: …"`) and serde derives | Until 3.3.2, `SkErr{code, msg}` kept the message but had no display text and no JSON codec. From 3.3.2 `sk_err_to_str` gives `"<kind>: <message>"`, and `serial_error.cyr` gives `{"InvalidDate":"…"}` JSON | Fixed in 3.3.2 (roadmap #17) |
| Negative inputs to `babnum_from_value`, `cuneiform_digit`, `to_greek_numeral`, `meru_prastara`, `katapayadi_encode*`, `to_devanagari_digits` and `sothic_drift` | The u32/usize argument types ruled them out | Until 3.3.1, a garbage `Ok` or `""`, and `sothic_drift(-4)` gave -1.0. From 3.3.1 the Result-returning functions return Err, `sothic_drift` wraps into the previous cycle, and the three total renderers document `""` | Fixed in 3.3.1 (roadmap #18) |
| `star(code)` with a hand-built out-of-range StarName | Unrepresentable | Until 3.3.1 it aborted in `vec_get`. From 3.3.1 the lookups return 0 and `heliacal_rising` / `star_rise_azimuth` return Err; `star_code_valid` checks a code | Fixed in 3.3.1 (roadmap #18) |
| `isopsephy` | varna 1.0 refused ϛ, ϟ and ϡ | varna ≥ 2 maps them (`"ϛϟϡ"` gives 996) | Accepted |
| `from_roman` case folding | Unicode `to_uppercase`, so `"ıv"` is 4 | ASCII only, so `"ıv"` is an Err | Accepted |
| `rod_numeral_to_str(i64::MIN)` | `unsigned_abs` printed the digits | Prints `"-[]"` | Accepted |
| Public f64 constants (`GREGORIAN_EPOCH_JDN`, `HEBREW_EPOCH_JDN`, `SAROS_DAYS`, the epoch constants, …) | `const` | Lazily set globals that read 0 until their module initialises. Functions are unaffected. Gregorian, Coptic and Persian have `*_epoch_jdn()` accessors; Hebrew has none | Accepted; `usage.md` says so |
| Unit enums in `islamic` and `aztec` | serde as variant-name strings | `*_name` / `*_from_name` only, with no standalone `*_to_json` | Accepted (the struct codecs use them) |
| `heliacal_rising` error text | Printed `jdn_start` as an f64 | Prints it truncated to an integer | Accepted |
| Bench workloads | Each criterion iteration runs an N-op loop | Each `_b_` call is one op. 13 of 16 do 1/N of the work, four use narrower inputs, and `cubic_newton` drops x³ + 6x − 20 | Accepted; not comparable to criterion numbers |
| Integration JDN round trips | Within `f64::EPSILON` | Within 1e-7. The fuzz harness checks exact round trips | Accepted |
| `&'static str` fields (star names, decan names, Antikythera cycles) | serde_json's borrowed deserialization refused escaped strings | Escaped strings are accepted | Accepted in 3.3.2 (roadmap #13 dropped: format-copying only) |
| `sk_f64_display` in error messages | Rust's `Display` printed every digit | \|x\| ≥ 1e21 and \|x\| < 1e-6 are written in exponent form. The digits can differ as in the next row | Accepted in 3.3.2 (roadmap #14 dropped: format-copying only) |
| Text of some floats in the JSON output | serde_json writes the shortest digits that read back, and an exponent below 1e-5 and from 1e16 up | bayan's text. A finite value always reads back to the same f64. From 1e-6 up to 1e-5 and from 1e16 up to 1e21 it has no exponent (`0.000001`, `100000000000000000.0`). Some values get more digits than the shortest (`791.3344688713551` for 791.334468871355) or another last digit | Accepted: it is a format, and the value is the same. Recorded at 3.5.0; until then the source comments said that the text was serde_json's |
| `nikhilam_from_json`, `meru_from_json` above i64::MAX | serde_json read any u64 | Refused, because i64 cannot hold it. From 3.5.0 the message names the limit | Accepted |

## Consequences

- **Positive:**
  - The tree holds one implementation.
  - No stale `cargo` instruction or `rust-old/` path is left to mislead a contributor or an
    agent.
  - Knowledge that lived only in the Rust (sources, glosses, differences) is now in the tree.
- **Negative:**
  - Reading the Rust needs git and the `2.0.0` tag. A shallow clone without tags must run
    `git fetch --tags` first.
- **Neutral:**
  - CHANGELOG entries up to 3.3.0 still name `rust-old/`, as history.
  - The `ADR-008` filename keeps "rust-oracle".

## Alternatives considered

- **Keep `rust-old/`.** Rejected. It duplicates the tag byte for byte, and it kept attracting
  instructions (cross-check here, run `cargo bench` here) that the project's rules forbid.
- **Move it to a branch or a separate repository.** Rejected as unnecessary, because the
  `2.0.0` tag already holds it.

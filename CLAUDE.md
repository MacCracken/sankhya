# Sankhya — Claude Code Instructions

## Project Identity

**Sankhya** (Sanskrit: सांख्य — enumeration/analysis) — Ancient mathematical systems,
historical calendars, and archaeoastronomy for AGNOS.

- **Type**: Cyrius library (ported from Rust v2.0.0; the Rust source is in git at tag `2.0.0`)
- **License**: GPL-3.0-only
- **Compiler**: Cyrius 6.7.24 — pinned in `cyrius.cyml` `[package].cyrius`
- **Version**: SemVer 3.5.1 — `VERSION` at the project root is the source of truth
  (`cyrius.cyml` derives it via `${file:VERSION}`); do not inline the number elsewhere
- **Consumers**: hisab (higher mathematics, as an optional companion), and the wider AGNOS
  ecosystem needing historical/ancient computations, calendar systems, or archaeoastronomy

## Modules

| Module | Contents |
|--------|----------|
| `error` | `SankhyaError` codes + `SkErr {code, msg}` record (message-preserving), `sk_fail`/`sk_result_code`, `sk_err_to_str` display text (JSON in `serial_error`) |
| `util` | Euclidean `rem_euclid`/`div_euclid`/`int_abs`, string case helpers, `sk_vec_sort`, static storage for the tables kept between calls (`_sk_keep_*`) |
| `f64_util` | `f64_rem`/`f64_floor_mod`/`sankhya_f64_round_half_away`/`sankhya_f64_approx_eq`, Display text for messages, shared `J2000_JDN`/`JULIAN_YEAR_DAYS` |
| `mayan` | Vigesimal numbers, Long Count, Tzolkin, Haab, Calendar Round, Venus tables |
| `babylonian` | Sexagesimal numbers, Saros cycle, reciprocals, Plimpton 322, Heron's sqrt |
| `egyptian` | Unit fractions, doubling multiplication, division, stellar decans, Sothic cycle |
| `vedic` | Nikhilam multiplication, Sulba Sutra, Katapayadi, Meru Prastara |
| `chinese` | Rod numerals, Chinese Remainder Theorem, magic squares, Sexagenary cycle |
| `greek` | Golden ratio, sieve, GCD/LCM, Archimedes' pi, Antikythera, isopsephy |
| `roman` | Roman numeral conversion, validation, arithmetic (I–MMMCMXCIX) |
| `islamic` | Al-Khwarizmi algebra, Khayyam cubics, completion of the square, Hijri calendar |
| `gregorian` | Proleptic Gregorian calendar, JDN conversion, leap years |
| `coptic` | 13-month Alexandrian calendar, Anno Martyrum |
| `persian` | Solar Hijri (Jalaali), jalaali-js breaks algorithm (valid −61..3177 AP), Nowruz |
| `hebrew` | Lunisolar, Metonic cycle, molad, dehiyyot, 6 year types |
| `aztec` | Tonalpohualli (260-day), Xiuhpohualli (365-day), Calendar Round |
| `astro` | Coordinate systems, star catalog, precession, heliacal rising, monument alignment |
| `epoch` | Precession, precessional ages, Seven Sages, cycle alignment, unified `convert()`/`correlate()` |
| `logging` | sakshi structured logging init (replaces Rust `tracing`) |
| `serial_*` | Hand-written round-trip JSON via bayan, one per module: `<type>_to_json` and a Result-returning `<type>_from_json` with serde's checks (ADR-009) |

`src/lib.cyr` aggregates all modules (dependency order); `cyrius distlib` bundles them into
`dist/sankhya.cyr` for consumers. `src/main.cyr` is a minimal smoke test only.

## Dependencies

- **bayan** (folded stdlib) — JSON serialize + parse, replacing serde/serde_json (round-trip).
- **sakshi** (folded stdlib) — structured logging, replacing tracing.
- **math** + **ganita** (stdlib) — f64 constants/parse and extended math (pow/hypot/tan/asin/acos/atan2).
- **varna** (git dep, always-on) — Unicode numeral rendering (chinese/egyptian/greek/vedic/babylonian).
- **itihas** (git dep, always-on) — `epoch` historical context (eras/civilizations/events).
- **avatara** (git dep, always-on) — `epoch` Saptarishi archetype profiles, via its
  `dist/avatara-json.cyr` bundle (the profile JSON codec; bayan comes from the stdlib monolith).

> The Rust crate gated varna/itihas/avatara behind optional Cargo features. Cyrius features
> cannot gate code yet (no feature → define link, no transitive features), so they are
> **always-on** dependencies here — full functional parity, nothing dropped. Optional deps are
> the roadmap's 3.7.x line (`docs/development/roadmap.md`), pending that Cyrius support.

## Key Principles

- **All math must be historically accurate** — real formulas, real correlations, cite primary sources.
- **Accuracy is the oracle** — a value is right when it agrees with its primary source (Meeus,
  Dershowitz & Reingold, the tablets, …), checked independently, never because another
  implementation agrees. **Rust parity was functional only:** the port carries every capability
  of the Rust 2.0.0 crate (complete at 3.0.0), and the Rust shows what a function is for
  (`git show 2.0.0:src/<module>.rs`, also `tests/`, `benches/`, `examples/`). Its values,
  messages and formats are not a reference; it had real errors (ADR-008). Record a change to
  established output in the CHANGELOG, and a design-level one in an ADR (ADR-007 input guards
  and ADR-008 accuracy corrections, 3.1.3; ADR-009 Result-returning decoders, 3.2.0; ADR-010
  context decoding through itihas's and avatara's codecs, 3.3.0; ADR-011 the differences from
  the Rust, recorded when `rust-old/` was retired; ADR-012 accuracy corrections, 3.3.3; ADR-013 heliacal
  visibility, proper motion and the Persian range, 3.4.0).
- **Zero panics** — no `unwrap`; every fallible path returns a `Result` (`Ok`/`sk_fail`) or a
  sentinel; check every fallible stdlib call. The adversarial suite enforces "Err or finite, never NaN/Inf".
- **Euclidean modulo for calendars** — `rem_euclid`/`div_euclid` (not bare `%`/`/`) wherever an
  operand can be negative (pre-epoch dates). The single most common port bug.
- **f64 discipline** — no float literals; `f64_from(int)` / `f64_parse("x.y")`; guard NaN/Inf; keep
  1e-15 tolerances for algebraic paths, loosen to ~1e-12 for transcendentals on aarch64.
- **`#must_use`** on pure functions whose result is a bug to discard.
- **Cyrius attributes use bare `#attr`**, not Rust's `#[attr]` (which is a silent no-op comment).
  Recognized: `#must_use`, `#deprecated("reason")`, `#regalloc N`, `#derive(...)`. `#[non_exhaustive]`
  and `#[inline]` have no Cyrius equivalent — dropped in the port.
- **Self-contained modules** — no `include` lines in any `src/*.cyr` listed in `[lib].modules`
  (the distlib bundler strips them; stdlib/deps resolve from the consumer's `[deps]`). Only
  `lib.cyr` (last) and `.tcyr`/`.bcyr` test files carry includes.
- **Nothing kept between calls lives on the heap.** A table that is built on first use and held in
  a global is copied to static storage (`_sk_keep_*` in `util`), because `alloc_reset()` and a
  caller's `alloc_push()` scope both take heap memory back. A table that a dependency keeps on the
  heap is read once and copied (`_sk_keep_signs`), never held. Add its reader to
  `tests/tcyr/kept_tables.tcyr`.
- **Never skip benchmarks** — the CSV history is the proof.

## Toolchain

| Action | Command |
|--------|---------|
| Resolve sibling deps | `cyrius deps` |
| Vendor stdlib | `cyrius lib sync` |
| Build smoke test | `cyrius build src/main.cyr build/sankhya && ./build/sankhya` |
| Run all tests | `cyrius test tests/tcyr` (each `.tcyr` prints "N passed, 0 failed") |
| Run benchmarks | `cyrius bench tests/sankhya.bcyr` |
| Build dist bundle | `cyrius distlib` → `dist/sankhya.cyr` |
| Lint / format | `cyrius lint <file>` / `cyrius fmt <file> [--check]` |
| Full gate | `cyrius audit` (CI runs it) |
| Coverage gate | `cyrius coverage --exec --min 90` |
| Dependency policy | `./scripts/dep-policy.sh` (after `cyrius deps`) |

**Never run `cargo` / `clippy` / `rustc` / `cargo-audit` / `cargo-deny`** against the project —
those are stale pre-3.0 references. Rust survives only in git history, at tag `2.0.0`.

## Development Process

### P(-1): Scaffold Hardening (before new features)
0. Read roadmap, CHANGELOG, open issues. 1. Test + benchmark sweep. 2. Cleanliness check
(`cyrius build`, `cyrius test`, `cyrius lint`). 3. Baseline benchmarks. 4. Internal deep review
(gaps, correctness vs the Rust 2.0.0 source, logging/errors, docs). 5. External research. 6. Cleanliness
check. 7. Tests/benchmarks from findings. 8. Post-review benchmarks. 9. Repeat if heavy.

### Work Loop (continuous)
1. Work phase. 2. Cleanliness check (`cyrius build src/main.cyr build/sankhya && ./build/sankhya`,
`cyrius test tests/tcyr`). 3. Test + benchmark additions. 4. Run benchmarks. 5. Internal review.
6. Cleanliness check. 7. Deeper tests. 8. Benchmarks again — prove the wins. 9. If review heavy →
step 5. 10. Documentation (CHANGELOG, roadmap, sources, ADRs). 11. Version check (VERSION ↔
`cyrius.cyml` via `${file:VERSION}`). 12. **Release benchmark gate (MANDATORY)** — full suite, record
CSV deltas, confirm no regressions. 13. Return to step 1.

## DO NOT

- **Do not commit or push** — the user handles all git operations.
- **NEVER use `gh` CLI** — use `curl` to the GitHub API only.
- **NEVER bump version** (VERSION / cyrius.cyml) unless the user explicitly says to.
- Do not add unnecessary dependencies.
- Do not use panics/`unwrap` equivalents in library code.
- Do not skip benchmarks before claiming performance improvements.
- Do not commit `build/` or `lib/` (vendored stdlib).
- Do not hardcode toolchain versions in CI YAML — `cyrius = "X.Y.Z"` in `cyrius.cyml` is the source of truth.

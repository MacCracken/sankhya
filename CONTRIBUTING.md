# Contributing to Sankhya

Thank you for your interest in contributing to Sankhya.

Sankhya is a Cyrius library (toolchain pinned in `cyrius.cyml`), ported from the Rust
v2.0.0 crate, whose source is in git at the `2.0.0` tag. The port carries every capability
of that crate. Correctness is judged against primary sources, not against the Rust (see
[The Rust crate](#the-rust-crate)).

## Development Workflow

1. Fork and clone the repository
2. Create a feature branch from `main` (e.g. `port/haab`, `fix/hebrew-molad`)
3. Make your changes in `src/*.cyr` and `tests/tcyr/*.tcyr`
4. Run `cyrius test tests/tcyr` to validate (and `cyrius bench tests/sankhya.bcyr`
   if performance is touched)
5. Push the branch and open a pull request against `main`

Keep PRs focused on one module or one logical change. A PR that changes a domain
module's output should say which primary source it was checked against, and how.

## Prerequisites

- The Cyrius version pinned in `cyrius.cyml` (`[package].cyrius`; `cyriusly install <version>`)

## Commands

| Command | Description |
|---------|-------------|
| `cyrius build src/main.cyr build/sankhya` | Build the smoke-test binary |
| `CYRIUS_DCE=1 cyrius build src/main.cyr build/sankhya` | Build (dead-code-elimination optimized) |
| `./build/sankhya` | Run the CLI smoke test |
| `cyrius test tests/tcyr` | Run the full suite (38 `.tcyr` suites, 2,613 assertions) — expect `38 passed, 0 failed` |
| `cyrius bench tests/sankhya.bcyr` | Run the 24 benchmarks |
| `cyrius lint <file>` | Lint one file (CI lints every `src/*.cyr`) |
| `cyrius fmt <file> --check` | Check formatting (`cyrius fmt <file>` rewrites in place) |
| `cyrius distlib` | Build the consumer bundle `dist/sankhya.cyr` |
| `./scripts/bench-history.sh` | Run benchmarks + record history to `bench-history.csv` |
| `cyrius audit` | Full gate: fmt, lint and docs over `src/` and `tests/`, then suites and benches |
| `cyrius coverage --exec --min 90` | Execution coverage of `src/` functions, gated at 90 % |
| `./scripts/dep-policy.sh` | Dependency policy: include safety, first-party tag-pinned deps, licences |

## Layout

- `src/*.cyr` — 38 source files: 15 domain modules (`mayan`, `babylonian`,
  `egyptian`, `vedic`, `chinese`, `greek`, `roman`, `islamic`, `gregorian`,
  `coptic`, `persian`, `hebrew`, `aztec`, `astro`, `epoch`), the foundation
  (`error`, `util`, `f64_util`, `logging`), a per-module `serial_*.cyr` JSON
  layer, `lib.cyr` (the include-only aggregator), and `main.cyr` (smoke test)
- `tests/tcyr/*.tcyr` — 38 test suites (per-module, serial round-trip,
  integration, adversarial/never-panic, malformed JSON, lazy init, kept tables and
  numerals, shared names, usage examples); plus `tests/foundation.tcyr`
- `tests/sankhya.fcyr` — the fuzz harness (20,000 rounds)
- `tests/sankhya.bcyr` — 24 benchmarks
- `dist/sankhya.cyr` — the single-file bundle consumers include (built by
  `cyrius distlib`)

## Adding a Module

1. Create `src/module_name.cyr`. It must be include-free — the `distlib` bundler
   strips includes and resolves stdlib/deps from the consumer's `[deps]`.
2. Create `src/serial_module_name.cyr` with hand-written
   `<type>_to_json` / `<type>_from_json` functions (Cyrius has no serde derive).
3. Add both files to the `[lib].modules` list in `cyrius.cyml`, in dependency
   order, before `src/lib.cyr` (which is always last).
4. Add `include "module_name.cyr"` (and the serial file) to `src/lib.cyr`.
5. Add a test suite `tests/tcyr/module_name.tcyr` covering the happy path,
   serial round-trips, and adversarial/never-panic inputs.
6. Cite the primary source for every algorithm and constant, and pin each with a test
   against an externally known value (ADR-008 shows the standard).
7. Update the README module table.
8. Verify: `cyrius build src/main.cyr build/sankhya && cyrius test tests/tcyr`.

## The Rust crate

The Rust v2.0.0 crate (9,857 lines, 17 files) is not in the tree: read it from git at
the `2.0.0` tag, where it sits at the repo root. It is not built, tested or maintained,
and `cargo` is never run against it.

```sh
git show 2.0.0:src/hebrew.rs             # a module (tests are its #[cfg(test)] mod)
git show 2.0.0:tests/integration.rs      # also tests/adversarial.rs, benches/, examples/
```

- **It sets the port's functional scope.** Every capability it had exists here
  (complete at 3.0.0). Read it to see what a function is for.
- **It is not a reference for values, messages or formats.** Accuracy against the
  primary source decides. The Rust had real errors, and where it disagreed with its own
  sources, sankhya follows the sources (ADR-008).
- **Record changes:** a change to established output goes in the CHANGELOG, and a
  design-level one in an ADR. Where sankhya's behaviour differs from the Rust:
  - ADR-007: input guards
  - ADR-008: accuracy corrections
  - ADR-009: Result-returning decoders
  - ADR-010: context decoding
  - ADR-011: the rest, found when `rust-old/` was retired

The Rust crate gated `varna` / `itihas` / `avatara` behind optional Cargo
features. Cyrius features cannot gate code yet, so those siblings are
**always-on** here — full functional parity, nothing dropped. Optional deps are
the roadmap's 3.7.x line, pending that Cyrius support.

## Code Style

- No `unwrap`/`panic` equivalent — all errors via `Result` (`Ok` / `sk_fail`
  with a `{ code, message }` record)
- No serde derive — hand-written `<type>_to_json` / `<type>_from_json` (bayan)
- `rem_euclid` / `div_euclid` for calendar modulo (never bare `%` across zero)
- f64 via `f64_from` / `f64_parse`; validate NaN/Infinity on public f64 inputs
- `#must_use` on pure functions (bare `#attr` form, not Rust `#[attr]`)
- `(0 - N)` for negative year literals (no negative literals in Cyrius)
- Enum values for struct field offsets; accessor functions for struct fields
- A table kept in a global goes to static storage (`_sk_keep_*` in `util`), and its
  reader into `tests/tcyr/kept_tables.tcyr`
- Structured logging via `sakshi` (`sankhya_log_init`), never `println` for logs
- Comments with `#`

## Testing

- Full suite in `tests/tcyr/` (run via `cyrius test tests/tcyr`) — per-module,
  serial round-trip, integration, and adversarial/never-panic coverage
- Foundation checks in `tests/foundation.tcyr`
- Smoke test in `src/main.cyr` (run via `./build/sankhya`)
- Benchmarks in `tests/sankhya.bcyr` (run via `cyrius bench tests/sankhya.bcyr`
  or `./scripts/bench-history.sh`)
- Target: `38 passed, 0 failed`, `tests/foundation.tcyr` at 0 failed, and `fuzz: ok`

## Commits

- One logical change per commit
- Descriptive messages

## License

By contributing, you agree that your contributions will be licensed under GPL-3.0-only.

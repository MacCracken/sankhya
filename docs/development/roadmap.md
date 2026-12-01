# Development Roadmap

> **Current**: 3.4.0 | **Compiler**: cyrius 6.7.18 | The Rust→Cyrius port finished at 3.0.0

This is the open work, planned as release lines. Finished work is in
[CHANGELOG.md](../../CHANGELOG.md), and the current numbers (lines, suites, assertions, benches)
are in [state.md](state.md).

- **Order:** the lines run in the order listed. A line that waits on an upstream release moves
  up when that release ships.
- **Releases within a line:** a line opens with its `.0` release. Follow-ups, and items that
  land as their prerequisites arrive, ship as patch releases within it.
- **Gates:** every release passes the gates below, records its benchmark rows, and goes in an
  ADR when it changes established output.
- **Shipped:** 3.4.0 closed the visibility and calendar-range line: the heliacal rising
  model, star proper motion and the Persian range (ADR-013). Every line left waits on an
  upstream release, so none is ready to start.

| Line | Theme | Status |
|------|-------|--------|
| [3.5.x](#35x--leaner-dependencies) | Leaner dependencies | Waits on itihas, avatara and varna releases |
| [3.6.x](#36x--decode-error-positions) | Decode error positions | Waits on bayan |
| [3.7.x](#37x--optional-sibling-deps) | Optional sibling deps | Waits on cyrius |

## 3.5.x — Leaner dependencies

**Goal:** smaller binaries and a build with no warnings. Each item ships in a 3.5.x patch as
soon as the sibling release it needs exists. sankhya then moves its pin.

- **A thin bayan profile** (needs itihas):
  - **The cost now:** `lib/bayan.cyr` carries about 350 KB of Unicode tables that DCE cannot
    drop, so every DCE binary has been 282 KB larger since 3.1.0.
  - **Why it's blocked:** sankhya uses only bayan's JSON layer, but it cannot take
    `dist/bayan-json.cyr` while itihas's sidecar names the `bayan` monolith; then both would
    define the JSON symbols. This is still so at itihas 2.7.0.
  - avatara's `dist/avatara-json.cyr` already leaves the choice to the consumer.
- **A numerals-only varna profile** (needs varna):
  - varna 2.6.0's `dist/varna.cyr` is 599,119 B of source, and DCE keeps 54,976 B more of it
    per binary than 2.5.2 did.
  - sankhya uses only the numeral tables and one transliteration table, and
    `dist/varna-core.cyr` has the same module list, so it is no thinner.
- **The horizontal rod glyphs in varna** (needs varna). Since 3.3.3, sankhya carries the nine
  horizontal counting-rod glyphs (U+1D369–71) itself, because varna has only the vertical
  ones (ADR-012). Once varna carries them, that table goes.
- **No duplicate `xalloc`** (needs itihas and avatara). Both bundles define it,
  `dist/avatara-json.cyr` included.
  - Every call binds to avatara's copy, so itihas loses only its message for a non-positive
    size; both exit 134.
  - The fix is a prefixed name upstream. This duplicate is the build's only compiler warning.

**Done when:** the DCE smoke binary is back near its 3.1.0 size (520 KB, against 859 KB at
3.3.3), and a build prints no warnings.

## 3.6.x — Decode error positions

**Goal:** decode errors say where the input is wrong, not only what is wrong.

- **Positions in every decode error** (needs bayan): once bayan's value tree keeps line and
  column, every `<type>_from_json` Err can end with "at line L column C".

**Done when:** `serial_malformed` checks the position on each decoder's errors.

## 3.7.x — Optional sibling deps

**Goal:** let a consumer leave out varna, itihas or avatara. Today all three are always-on
(ADR-006), so no capability is missing; only the option to leave a dep out is.

- **Optional deps** (needs cyrius):
  - **What exists:** Cyrius has `optional = true` deps and `[features]` (since 6.3.1). A
    feature only decides whether a dep is vendored, though. It defines no `#ifdef` symbol,
    and only the root manifest's `[features]` are read.
  - **The problem:** gating the code today would make every consumer pass matching
    `--features` and `-D` flags by hand.
  - **What it needs:** a feature → define link and transitive feature resolution in cyrius.
  - **Default:** stays all-on, so the change is not breaking.
- **Wider varna script coverage**, which becomes worth doing once varna is optional.

**Done when:** `dist/sankhya.cyr` builds without each of the three deps. The functions that
need a missing dep are then absent, or return an Err, and say which.

## Unscheduled

- **Upstream report, with no sankhya release:** `cyrius audit`'s fmt, lint and docs walkers
  share one directory vec, and each appends the subdirectories it enters. The docs walk
  therefore visits `tests/tcyr/` three times and the lint walk twice. This has not been filed
  with cyrius yet. Until it is fixed, count with `cyrdoc --check <file>` per file.
- **Demand-gated:**
  - Display formatting beyond `<type>_to_str`. The Rust `Display` impls became the string
    accessors that the serial layer already uses.
  - More calendar systems or numeral scripts, as consumers ask for them.

## Verification

Every release passes these gates.

| Gate | Command | Expected |
|------|---------|----------|
| Tests | `cyrius test tests/tcyr` | `35 passed, 0 failed` |
| Foundation | `cyrius build tests/foundation.tcyr build/f && ./build/f` | `0 failed` |
| Fuzz | `cyrius build tests/sankhya.fcyr build/fz && ./build/fz` | `fuzz: ok` (20,000 rounds) |
| Benchmarks | `./scripts/bench-history.sh` | 24 benches, appended to `bench-history.csv` and `benchmarks.md` |
| Smoke test | `cyrius build src/main.cyr build/sankhya && ./build/sankhya` | `sankhya <VERSION> (cyrius port)`; CI checks it against `VERSION` |
| Docs | `cyrdoc --check <file>` | 0 undocumented in every `src/` and `tests/` file |
| Lint / format | `cyrius lint <file>` / `cyrius fmt <file> --check` | 0 warnings, clean, for every `src/*.cyr` (CI gates both) |
| Bundle | `cyrius distlib --check` | `dist/sankhya.cyr` current (CI gates it) |
| Audit | `cyrius audit` | exit 0: fmt, lint and docs over `src/` and `tests/`, then suites and benches (CI gates it) |
| Coverage | `cyrius coverage --exec --min 90` | gate OK (95 % of `src/` functions executed; CI gates it) |
| Dependency policy | `./scripts/dep-policy.sh` | `dep-policy: clean` (CI gates it) |

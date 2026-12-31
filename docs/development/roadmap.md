# Development Roadmap

> **Current**: 3.5.1 | **Compiler**: cyrius 6.7.24 | The Rust→Cyrius port finished at 3.0.0

This is the open work, planned as release lines. Finished work is in
[CHANGELOG.md](../../CHANGELOG.md), and the current numbers (lines, suites, assertions, benches)
are in [state.md](state.md).

- **Order:** the lines run in the order listed. A line that waits on an upstream release moves
  up when that release ships.
- **Releases within a line:** a line opens with its `.0` release. Follow-ups, and items that
  land as their prerequisites arrive, ship as patch releases within it.
- **Gates:** every release passes the gates below, records its benchmark rows, and goes in an
  ADR when it changes established output.
- **Shipped:** 3.5.0 opened the leaner-dependencies line and met its size goal, which cyrius
  6.7.21 made possible. What is left in every line waits on an upstream release, so none is
  ready to go on. 3.5.1 is a repair outside the lines: a program can have sankhya beside abaco
  and hisab.

| Line | Theme | Status |
|------|-------|--------|
| [3.5.x](#35x--leaner-dependencies) | Leaner dependencies | Open at 3.5.0; the rest waits on varna, itihas and avatara |
| [3.6.x](#36x--decode-error-positions) | Decode error positions | Waits on bayan |
| [3.7.x](#37x--optional-sibling-deps) | Optional sibling deps | Waits on cyrius |

## 3.5.x — Leaner dependencies

**Goal:** smaller binaries and a build with no warnings. Each item ships in a 3.5.x patch as
soon as the sibling release it needs exists. sankhya then moves its pin.

**The size goal is met at 3.5.0.** Since cyrius 6.7.21 a DCE binary leaves out the literals and
tables that only dead code reads: the smoke binary is 41,664 B, where 3.4.0's was 859,032 B and
the goal was about 520 KB. That closes two items that asked for thinner bundles, because nothing
is left for them to save:

- **A thin bayan profile:** bayan's Unicode tables no longer reach a program that does not read
  them. A program that converts one Gregorian date is 70,696 B in all.
- **A numerals-only varna profile:** a program that writes one cuneiform number is 75,112 B.
  The bundle's size costs a consumer source text to compile, and nothing in the binary.

Still open:

- **The horizontal rod glyphs in varna** (needs varna). Since 3.3.3, sankhya carries the nine
  horizontal counting-rod glyphs (U+1D369–71) itself, because varna has only the vertical
  ones (ADR-012). Once varna carries them, that table goes. 2.7.0 does not have them.
- **No duplicate `xalloc`** (needs itihas and avatara). Both bundles define it,
  `dist/avatara-json.cyr` included. This is still so at itihas 2.7.1 and avatara 2.17.1.
  - Every call binds to avatara's copy, so itihas loses only its message for a non-positive
    size; both exit 134.
  - The fix is a prefixed name upstream. This duplicate is the only warning in a DCE build. A
    build without DCE also gets the compiler's advice on large static data (over 128 KB in the
    whole program, most of it the dependencies').

**Done when:** a build prints no warnings.

## 3.6.x — Decode error positions

**Goal:** decode errors say where the input is wrong, not only what is wrong.

- **Positions in every decode error** (needs bayan): once bayan's value tree keeps line and
  column, every `<type>_from_json` Err can end with "at line L column C".
  - At cyrius 6.7.24 the tree keeps a byte offset for numbers only (`bayan_json_v_num_pos`), and
    the parser one for a document it refuses. Strings, objects, arrays, `true`, `false` and
    `null` have none, so most of these errors still have no place to name.

**Done when:** `serial_malformed` checks the position on each decoder's errors.

## 3.7.x — Optional sibling deps

**Goal:** let a consumer leave out varna, itihas or avatara. Today all three are always-on
(ADR-006), so no capability is missing; only the option to leave a dep out is.

- **Optional deps** (needs cyrius):
  - **What exists:** Cyrius has `optional = true` deps and `[features]` (since 6.3.1). A
    feature only decides whether a dep is vendored, though. It defines no `#ifdef` symbol,
    and only the root manifest's `[features]` are read. Since cyrius 6.7.20 a feature can also
    name the optional dep of its own name; the rest is unchanged at 6.7.24.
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
  therefore visits `tests/tcyr/` three times and the lint walk twice. At cyrius 6.7.24 it still
  does: one undocumented function there is reported as three, and one long line as two. This has
  not been filed with cyrius yet. Until it is fixed, count with `cyrdoc --check <file>` per file.
- **Demand-gated:**
  - Display formatting beyond `<type>_to_str`. The Rust `Display` impls became the string
    accessors that the serial layer already uses.
  - More calendar systems or numeral scripts, as consumers ask for them.

## Verification

Every release passes these gates.

| Gate | Command | Expected |
|------|---------|----------|
| Tests | `cyrius test tests/tcyr` | `38 passed, 0 failed` |
| Foundation | `cyrius build tests/foundation.tcyr build/f && ./build/f` | `0 failed` |
| Fuzz | `cyrius build tests/sankhya.fcyr build/fz && ./build/fz` | `fuzz: ok` (20,000 rounds) |
| Benchmarks | `./scripts/bench-history.sh` | 24 benches, appended to `bench-history.csv` and `benchmarks.md` |
| Cross builds | `cyrius build --aarch64 tests/tcyr/integration.tcyr build/i`, and `--agnos`, `--win` | each builds (CI gates it; it runs none of them) |
| Smoke test | `cyrius build src/main.cyr build/sankhya && ./build/sankhya` | `sankhya <VERSION> (cyrius port)`; CI checks it against `VERSION` |
| Docs | `cyrdoc --check <file>` | 0 undocumented in every `src/` and `tests/` file |
| Lint / format | `cyrius lint <file>` / `cyrius fmt <file> --check` | 0 warnings, clean, for every `src/*.cyr` (CI gates both) |
| Bundle | `cyrius distlib --check` | `dist/sankhya.cyr` current (CI gates it) |
| Audit | `cyrius audit` | exit 0: fmt, lint and docs over `src/` and `tests/`, then suites and benches (CI gates it) |
| Coverage | `cyrius coverage --exec --min 90` | gate OK (95 % of `src/` functions executed; CI gates it) |
| Dependency policy | `./scripts/dep-policy.sh` | `dep-policy: clean` (CI gates it) |

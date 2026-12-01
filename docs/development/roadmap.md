# Development Roadmap

> **Current**: 3.3.0 | **Compiler**: cyrius 6.7.18 | The Rust→Cyrius port finished at 3.0.0

This file lists open work only. Finished work is in [CHANGELOG.md](../../CHANGELOG.md), and the
current numbers (lines, suites, assertions, benches) are in [state.md](state.md). Items keep their
numbers once given. A finished item is removed and its number is not reused: #2 was done in 3.1.2
and #3 in 3.3.0.

## Backlog

None of it blocks a release. Each item is its own work-loop cycle behind the cleanliness and
benchmark gates. Rows are in number order. #16 to #22 came out of the parity audit that
retired `rust-old/` (ADR-011).

| # | Item | Blocked on | Details |
|---|------|------------|---------|
| 1 | **Optional sibling deps** (`varna` / `itihas` / `avatara`) | cyrius | The Rust crate gated all three behind Cargo features. Here they are always-on (ADR-006), so nothing is missing; only the option to leave them out is. Cyrius has `optional = true` deps and `[features]` (since 6.3.1). A feature only decides whether a dep is vendored, though. It defines no `#ifdef` symbol, and only the root manifest's `[features]` are read. Gating the code would therefore make every consumer pass matching `--features` and `-D` flags by hand. This needs a feature → define link and transitive feature resolution in cyrius. |
| 4 | **Thin bayan profile** | itihas | `lib/bayan.cyr` carries about 350 KB of Unicode tables that DCE cannot drop, which has made every DCE binary 282 KB larger since 3.1.0. sankhya uses only bayan's JSON layer, but it cannot take `dist/bayan-json.cyr` while itihas's sidecar names the `bayan` monolith, because then both would define the JSON symbols. This is still blocked at itihas 2.7.0. avatara's `dist/avatara-json.cyr` leaves the choice to the consumer. |
| 5 | **Duplicate `xalloc`** | itihas, avatara | Both bundles define it, `dist/avatara-json.cyr` included. Since cyrius 6.6.20 every call binds to avatara's copy, so itihas loses only its message for a non-positive size; both exit 134. The fix is a prefixed name upstream. The duplicate is the only compiler warning in a normal build. |
| 6 | **varna bundle size** | varna | varna 2.6.0's `dist/varna.cyr` is 599,119 B of source, and DCE keeps 54,976 B more of it per binary than 2.5.2 did. sankhya uses only the numeral tables and one transliteration table. `dist/varna-core.cyr` has the same module list, so it is no thinner. A numerals-only profile would win the space back. |
| 7 | **`cyrius audit` miscounts** | cyrius | The fmt, lint and docs walkers share one directory vec, and each appends the subdirectories it enters. The docs walk therefore visits `tests/tcyr/` three times and the lint walk twice. Not yet filed with cyrius. Count with `cyrdoc --check <file>` per file instead. |
| 8 | **Gate CI on `cyrius audit`** | — | It has exited 0 since 3.1.3 (fmt, lint and docs), so CI could run it. It would also cover `tests/`, which CI's lint and fmt steps skip; the Rust Makefile linted tests, benches and examples too. |
| 9 | **Heliacal rising model** | — | The arcus visionis model, as the Rust had it, puts Sirius's first sighting about three weeks before the observed date. ADR-008 lists the corrections that were made. |
| 10 | **`solar_longitude` equation of centre** | — | It uses two terms; Meeus 25.4 has three, with T terms. This is the Rust's model. |
| 11 | **Rod-numeral glyphs** | — | `to_unicode_rods` uses the vertical (unit) glyphs in every place. Rod numerals alternate them with the horizontal forms U+1D369–71. This is the Rust's behaviour. |
| 12 | **Decode error positions** | bayan | Decode errors lack serde_json's ` at line L column C` suffix, because bayan's value tree keeps no positions. |
| 13 | **Borrowed-string fields** | — | `&'static str` fields (star names, decan names, Antikythera cycles) accept escaped strings. serde_json's borrowed deserialization refuses them. |
| 14 | **`sk_f64_display`** | — | Error messages write \|x\| ≥ 1e21 and \|x\| < 1e-6 in exponent form, where Rust's `Display` prints every digit. |
| 15 | **Persian outside −61..3177 AP** | — | Dates outside jalaali-js's range are extrapolated, as the Rust did. jalaali-js rejects them. |
| 16 | **CRT range** | — | `chinese_remainder` returns None once the product of the moduli passes 2^62. The Rust's u128 arithmetic solved any system whose answer fits u64. A 128-bit-safe mulmod would close the gap. |
| 17 | **`SankhyaError` text and JSON** | — | The Rust's thiserror `Display` (`"invalid date: …"`) and its serde derives have no Cyrius counterpart. `SkErr` keeps only the message. `integration.tcyr` tests a codec it defines itself. |
| 18 | **ADR-007 gaps** | — | Negative inputs to `babnum_from_value`, `cuneiform_digit`, `to_greek_numeral`, `meru_prastara`, `katapayadi_encode*`, `to_devanagari_digits` and `sothic_drift` return a garbage `Ok` or `""`. `star()` aborts on a hand-built out-of-range StarName code. |
| 19 | **Coverage gate** | — | The Rust CI required 85 % project and 80 % patch coverage (codecov). `cyrius coverage --min <pct>` exists, but nothing gates on it. |
| 20 | **Dependency policy** | — | The Rust `deny.toml` allowed four licences and refused unknown sources. Every dep here is first-party and pinned in `cyrius.lock`, and `cyrius deny` could keep it that way. |
| 21 | **Babylonian epoch value vs its doc** | — | `BABYLONIAN_EPOCH_JDN = 1607738.5` is the midnight that starts 1 Oct 312 BCE (Julian), the Macedonian Seleucid epoch. Its doc, in both the Rust and here, says 1 Nisannu SE 1 = 3 Apr 311 BCE, which is JDN 1607923. Settle which epoch the calendar means, then fix the value (an output change, ADR-008 style) or the doc. |
| 22 | **Younger Dryas anchors 50 years apart** | — | `YOUNGER_DRYAS_JDN` is 12,800 years before 2000 CE, but `YOUNGER_DRYAS_BP` counts Before Present from 1950, as BP does. The Rust has the same split. Pick one anchor. |

### Demand-gated

- Display formatting beyond `<type>_to_str`. The Rust `Display` impls became the string
  accessors that the serial layer already uses.
- More calendar systems or numeral scripts, as consumers ask for them.
- Wider varna script coverage, once optional deps (#1) land.

## Verification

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

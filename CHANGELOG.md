# Changelog

All notable changes to this project will be documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.1.0/),
and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [Unreleased]

## [3.5.1] — 2026-12-30

**A program can have sankhya beside abaco and hisab.** Four names of sankhya's were defined in one of
them, too. Each begins with sankhya now. No value changes. 38 suites: 2,613 assertions, plus 52 in
`tests/foundation.tcyr`, 0 failed.

### Changed

- ⚠ **Four names have a prefix, and the old ones are gone:**

  | Until 3.5.0 | From 3.5.1 | Also defined in |
  |---|---|---|
  | `mod_inverse(a, m, out)` | `sankhya_mod_inverse(a, m, out)` | abaco, as `mod_inverse(a, m)` |
  | `f64_round_half_away(x)` | `sankhya_f64_round_half_away(x)` | abaco |
  | `f64_approx_eq(a, b, tol)` | `sankhya_f64_approx_eq(a, b, tol)` | hisab |
  | `EPSILON_F64` | `SANKHYA_EPSILON_F64` | hisab |

  - **Why:** Cyrius has one namespace. For `mod_inverse` the number of parameters differs, and a
    program with both bundles did not compile ("duplicate fn 'mod_inverse' disagrees about arity").
    dhvani stands on abaco, so no program with sound could have sankhya. The other three gave a
    warning each, and the later definition served the whole program: hisab's `f64_approx_eq` calls
    two equal infinities equal, and sankhya's does not.
  - **What a program has to do:** one that called one of the four through sankhya renames the call. If
    it has neither abaco nor hisab, the compiler finds every one. If it has, a call of the old name
    reaches theirs: for `mod_inverse` the compiler refuses the number of arguments, and the other
    three are to be searched for. Where any rounding of halves away from zero will do, the standard
    library's `f64_round_ties_away` is the same function.
  - The old names could not stay as aliases, because they are what collides. No other repository of
    this family called sankhya's (2026-12-30).
- **`correlate` rounds the year with the standard library's `f64_round_ties_away`**, which is all that
  sankhya's own function does. The same bits.

### Added

- **`tests/tcyr/shared_names.tcyr`** (22 assertions): sankhya in a program that defines the four names
  itself, with other answers. It does not compile with 3.5.0's sources, and with any one of the other
  three names put back it fails. It also checks `sankhya_mod_inverse` itself, up to a modulus of
  2^63 − 1; only `chinese_remainder` had reached it before.
- The real bundles were built into one program as well: hisab 3.6.2, varna 2.7.0, itihas 2.7.2,
  avatara 2.17.1, sankhya and abaco 2.11.0, with abaco before sankhya and behind it. No name is
  defined twice, and each function gives its own library's answer.

## [3.5.0] — 2026-12-24

**What sankhya keeps between calls no longer sits on the heap, where the calling program could
take it back, and binaries are much smaller.** Cyrius moves 6.7.18 → 6.7.24. The library now
builds for agnos and Windows. "3.4.0" below means that release as it was built, with cyrius
6.7.18. 37 suites: 2,591 assertions (3.4.0 had 35 and 2,332), plus 52 in
`tests/foundation.tcyr` (40), 0 failed.

| Measure | 3.4.0 | 3.5.0 |
|---|---|---|
| Smoke binary, `CYRIUS_DCE=1` | 859,032 B | 41,664 B |
| A program that converts one Gregorian date, `CYRIUS_DCE=1` | 904,784 B | 70,696 B |
| A program that correlates a date, encodes and decodes it, `CYRIUS_DCE=1` | 1,097,296 B | 288,304 B |

### Changed

- ⚠ **`f64_fmod` is the standard library's now: exact, and truncating like C's `fmod`.** cyrius
  6.7.21 added the name. sankhya had a function of its own under it, which floored, and a second
  definition of a name serves the whole program: every caller of `f64_fmod` in a program that
  linked sankhya got the flooring one.
  - sankhya's is called **`f64_floor_mod`** and is otherwise unchanged. A program that called it
    through sankhya and depends on the flooring renames the call. The two differ where the
    operands have opposite signs (−370 by 360 is 350 floored, −10 truncated), and in the last
    bits where the quotient rounds.
  - Nothing inside sankhya called the flooring one.
- ⚠ **`f64_copysign`, `f64_is_nan` and `f64_is_finite` are the standard library's too**, for the same
  reason; sankhya no longer defines them. `f64_copysign` now takes the sign of −0.0 and of a
  NaN, which sankhya's ignored. The other two answer as before.
- **`f64_rem` and `f64_round_half_away` call the standard library**, instead of code of their own.
  - `f64_rem` gives the same bits: compared on 17 million pairs, subnormals, infinities and
    NaNs among them.
  - `f64_round_half_away(-0.0)` is −0.0, as in Rust; it was 0.0.
- **Toolchain and dependencies:** cyrius 6.7.18 → 6.7.24, varna 2.6.0 → 2.7.0, itihas 2.7.0 →
  2.7.1, avatara 2.17.0 → 2.17.1.
  - **A consumer of `dist/sankhya.cyr` needs cyrius 6.7.21 or later** and moves its pin together
    with the tag. On 6.7.20 the build stops at undefined functions.
  - `freelist` joins the standard-library modules that sankhya names.
- **agnos and Windows:** the library builds for both. 3.4.0 stopped there on two system-call names
  in itihas's HTTP client that neither target has; itihas 2.7.1 repaired it. All 37 suites and
  `tests/foundation.tcyr` pass on aarch64 under qemu, on agnos under mirshi and on Windows under
  wine; none of them has run on its own hardware or kernel. CI now builds all three.
- **The LICENSE notice says version 3 only**, as the manifest and the README always did.
  CONTRIBUTING says GPL-3.0-only as well.
- **The roadmap's 3.5.x line is open, and its size goal is met.** Since 6.7.21, cyrius leaves out of
  a DCE binary the library tables that the program does not read, so the thin bayan bundle and the
  numerals-only varna bundle have nothing left to save. The horizontal rod glyphs still wait on
  varna, and the duplicate `xalloc` on itihas and avatara.

### Fixed

- **A name, a month length, a star or a numeral could be read from memory that no longer held
  it.** sankhya builds its tables on first use and holds them in globals, but they were on the
  heap. A program can take the heap back:
  - `alloc_reset()` takes all of it, on any cyrius release;
  - `alloc_push()`, new in cyrius 6.7.19, routes every allocation, the library's own included,
    into memory of the caller's, which the caller reuses when its scope is over.

  From then on the library read whatever the program had written there. In 3.4.0,
  `gregorian_month_name(3)` is "April" before `alloc_reset()` and "?" after it. 3.4.0's source built
  with cyrius 6.7.24 gives the same two answers before and after a scope whose memory the program
  has written over. Other tables stop the program: the Devanagari digits end in a crash, and the
  list of decans in `vec: index out of bounds`.
  - **The repair:** each finished table is copied into a static array beside its global. All of
    them together are 19,216 bytes. The headers of the strings in them are copied too.
  - **varna's tables:** varna 2.7.0 keeps its numeral and transliteration tables the same way.
    sankhya now reads each of the six it uses once and copies the signs it needs, so its numerals
    hold as well, also in a program that has started a thread, where `alloc_push()` no longer
    works.
  - **What is left is varna's.** A program that calls varna itself, and takes back the memory that
    varna's table is in, gets varna's fault, and so does sankhya if it first asks for that table
    afterwards. Where it can, sankhya has varna build its tables from cyrius's freelist, which
    neither call reaches.
- **Integers from 2^63 to 2^64 − 1 are described as integers.** The JSON reader of cyrius 6.7.24
  reads them, where 6.7.18's refused the document. A field of a smaller type refuses them with
  serde_json's message (``invalid value: integer `9223372036854775808`, expected i64``), and a
  field that takes a float takes them.
  - `nikhilam_from_json` and `meru_from_json` read `u64` numbers. serde_json accepts all of these
    integers there; sankhya keeps a number in an i64 and cannot, and says so: ``invalid value:
    integer `9223372036854775808`, expected a u64 of at most 9223372036854775807``.
- **A float in a decode message is written as serde_json writes it:** `1e-6` and
  `1.8446744073709552e+19`, where 3.4.0 wrote `0.000001` and `18446744073709552000.0`. The JSON
  that sankhya writes is as before.
- **`CC_SIZE` and `CE_SIZE` are `CC_RECORD_SIZE` and `CE_RECORD_SIZE`.** mabda and yukti have
  constants of the old names with other values, and the last definition serves the whole program.
  With yukti's last, sankhya would have asked for 16 bytes for a 24-byte cycle record.
- **Nine comments said that a name lookup aborts on an index outside its table.** It has
  answered "?" since 3.1.3. Three test headers called compiler warnings expected that no longer
  appear, and ADR-009 said that bayan keeps no positions, which it now does for numbers.
- **The source comments said that the JSON text of every float is serde_json's.** It is not, and
  they and ADR-011 now say where it differs. sankhya writes no exponent from 1e-6 up to 1e-5 and
  from 1e16 up to 1e21, and some values get more digits than the shortest text
  (`791.3344688713551` for 791.334468871355) or another last digit. The output itself has not
  changed: a finite value reads back to the same f64, as before.
- **CI: a failed download of the toolchain installer passed as an installed toolchain.** Both
  workflows piped `curl` into `sh`, and an empty script succeeds. They download it first, with
  retries, and then run it.
- **CI: the unit-test step accepted "10 failed"**, because it looked for "0 failed".
- **Tests:** `tests/sankhya.tcyr`, the fuzz harness and the benchmarks end in `SYS_EXIT` and not in
  Linux's 60, which is another call on agnos. The `serial_chinese` suite includes the gregorian
  module it calls, which ends its two compiler warnings.

### Behaviour that comes with the toolchain

- A JSON document is refused when a string holds a raw control byte or bytes that are not UTF-8, and
  when a number does not fit an f64 (`1e400`, which 3.4.0 read as infinity).
- An integer above 2^64 − 1 or below −2^63 is a floating-point number, as in serde_json, and so is
  `-0`. 3.4.0 refused the document for the first two and read `-0` as 0.

### Added

- **`f64_floor_mod(x, y)`**, the flooring remainder under its new name.
- **`sk_de_u64(node)`** and **`sk_de_invalid_value(node, expected)`**, two more of the decoders'
  helpers.
- **`tests/tcyr/kept_tables.tcyr`:** the first use of every table inside scopes, their memory
  written over, and every table read again; then the same after `alloc_reset()`. Putting any one
  of the 62 kept tables, lists and records back on the heap fails it.
- **`tests/tcyr/kept_numerals.tcyr`:** every numeral sankhya writes with varna's signs, first used
  with the allocator as a started thread leaves it, and read again after `alloc_reset()`.

### Performance

- **Every benchmark is faster, by 16 to 66 %** (minimums of 9 interleaved rounds against 3.4.0, DCE
  bench binaries).
  - `serial/mcd_json_roundtrip` 779 → 334 µs, `epoch/correlate` 3.20 → 2.01 µs,
    `islamic/cubic_newton` 2.71 → 1.52 µs, `greek/sieve_10000` 83.9 → 62.4 µs.
  - The smallest gain is `persian/jdn_roundtrip_1000`, 618 → 520 ns.
  - `vedic/katapayadi_devanagari` 1,215 → 408 ns is partly sankhya's own: it looks up its ten
    consonants once. 3.4.0's source built with the new toolchain and dependencies takes 727 ns.
  - **The rest comes from the toolchain and its libraries.** That same build of 3.4.0's source is
    within −4 % and +6 % of 3.5.0 on the other 23. The copies into static storage cost nothing
    that shows.
- **`f64_rem` takes 21–24 ns a call,** where sankhya's own code took 61–66 ns on the same toolchain.
- **The 3.5.0 rows in `bench-history.csv`** hold averages, recorded with other work on the host (load
  about 13 on 16 threads). They carry `99f61cd`, because they were recorded before the 3.5.0
  commit.

## [3.4.0] — 2026-12-01

**Heliacal risings now agree with the dated record, star positions in the past and future
include proper motion, and the Persian calendar refuses years it does not define** (ADR-013;
the 3.4.x line). ⚠ **Output changes**, listed under Changed. Both output dumps are
byte-identical to 3.3.3, because none of them run the changed paths. 35 suites: 2,332
assertions (was 2,300), plus 40 in `tests/foundation.tcyr`, 0 failed.

### Changed

- ⚠ **`heliacal_rising` uses the classical arcus visionis test.** On the first morning that
  counts, at the moment the star is on the true horizon, the Sun is east of the meridian and
  at least the arcus visionis below the horizon; on the morning before, it was not.
  - **The old test** used the star's ecliptic-longitude elongation from the Sun. That
    ignored the observer's latitude and Sirius's −40° of ecliptic latitude, so Sirius came
    out about a month early in antiquity and 19 days early today.
  - **Each day is now judged** at 04:48 local mean time on its local date, so the observer
    longitude, which the old search ignored, now counts.
  - **Against the record**, the model is within a day of each dated rising:
    - the Canopus decree's 19 July 239 BCE at Memphis: exact;
    - Censorinus's 21 July 139 CE: 20 July;
    - Ptolemy's 22 July at 31° N: 21 July;
    - 3 August at Cairo today: 4 August.

    The old test gave 19 June, 21 June, 21 June and 15 July.
- ⚠ **`arcus_visionis(m)` is Schoch's 1924 table** (MNRAS 84): 9.5° at magnitude −1, 10.5°
  at 0, 11.5° at 1, 13.5° at 2 and 16° at 3, interpolated. It was 11 + 1.7m.
  - **Sirius uses 9.75°**, the classical equivalent of the 10° that Schaefer (2000) and
    Gautschy derive from dated Egyptian risings.
- ⚠ **`next_sopdet_rising` is `heliacal_rising` for Sirius** on the Memphis meridian. It was
  1 January + 200 days + 1 day per degree from 30° N, with no precession, which made it two
  weeks early by 2000 CE.
- ⚠ **`star_position_at` applies proper motion**, so `star_rise_azimuth` and the heliacal
  search do too.
  - The motions are Hipparcos new-reduction values (van Leeuwen 2007, VizieR I/311) for the
    20 catalog entries; the Pleiades take Alcyone's.
  - The motion is applied on the sphere, then precessed. Sirius sits 0.82° further north in
    239 BCE.
  - At J2000.0 the catalog position comes back unchanged, bit for bit.
- ⚠ **`persian_to_jdn` refuses a year outside −61..3177 AP** with `Err(InvalidDate)`, as
  jalaali-js does: the break table defines the calendar only there.
  - `jdn_to_persian`, `persian_is_leap` and `persian_year_days` have no error path, so they
    still extrapolate. Their docs now say the result is not the calendar there.
- **`egyptian.cyr` now calls `astro.cyr`,** so `astro.cyr` moved ahead of it in `lib.cyr` and
  in `[lib].modules`.
- **The roadmap is organized into release lines, not a numbered list.**
  - **The lines:**
    - **3.4.x, visibility and calendar range:** the heliacal model and Persian dates outside
      −61..3177 AP. This line is ready.
    - **3.5.x, leaner dependencies:** a thin bayan profile, a numerals-only varna profile, the
      horizontal rod glyphs moving into varna, and no duplicate `xalloc`. It waits on itihas,
      avatara and varna.
    - **3.6.x, decode error positions:** it waits on bayan.
    - **3.7.x, optional sibling deps:** it waits on cyrius.
  - **Each line states** its goal, what it waits on and when it is done. The `audit` miscount
    report and the demand-gated ideas sit under Unscheduled.
  - **Earlier "roadmap #n" references** in this CHANGELOG, the ADRs and the test comments name
    items that have since shipped. They stay as history.
- **Docs:** ADR-006, ADR-012, `state.md`, README, CLAUDE.md, CONTRIBUTING and the overview now
  point at release lines instead of item numbers. They also stop saying Cyrius has no feature
  system: it has `[features]` (since 6.3.1), but a feature cannot yet gate code. 3.4.0 closes
  the 3.4.x line, and the 3.5.x–3.7.x lines wait on upstream releases.

### Added

- **`star_pm_ra(name)` and `star_pm_dec(name)`**: a catalog star's proper motion, in mas/yr.
- **`persian_year_in_range(year)`**: 1 for a year in −61..3177 AP, else 0.
- **Tests pinning the changes to the record:**
  - `astro`: the four dated risings, Schoch's table, and Sirius's proper motion.
  - `egyptian`: Sopdet in 239 BCE, 139 CE and 2000.
  - `persian`: both ends of the range, and the refusals just outside it.
  - `usage_examples`: a new heliacal example in `docs/guides/usage.md`.
- **ADR-013.**

### Performance

- **`astro/heliacal_rising_sirius` is 19 % faster than 3.3.3** (274 → 223 µs; −18.6 % and
  −19.3 % in two interleaved 9-round A/B passes, DCE bench binaries, medians).
  - The first cut of the classical model cost +52 %, because it recomputed the star's
    place every day.
  - The search now refreshes it every 30 days. Precession and proper motion move it under
    5″ in that time.
  - The four dated risings come out the same either way.
- **No other row moved more than 3.5 % in either pass.**
  - `astro/precession_1000` was +2–3 % in both passes, on code that did not change.
- **The 3.4.0 rows in `bench-history.csv` were recorded at load 3.2,** so they read a little
  high: `serial/mcd_json_roundtrip` is 670 µs there, against about 620 µs on a quiet host.
  They carry `b15eddc`, because they were recorded before the 3.4.0 commit.

### Verified

- **Both output dumps (1,771 and 6,660 lines) are byte-identical to 3.3.3.**
  - None of the dump paths runs the heliacal search or `persian_to_jdn`.
  - The alignment dump computes at J2000.0, where proper motion is zero and the catalog
    position comes back unchanged.
- **All suites pass when built with `CYRIUS_DCE=1`** (2,372 assertions), and under
  `cyrius test --bounds`.
- **All the other gates pass:** the fuzz harness, `cyrius audit`, `./scripts/dep-policy.sh`,
  and execution coverage at 95 % (700 of 736 functions).

## [3.3.3] — 2026-12-01

**Four accuracy corrections, each checked against a source that does not reuse the old value**
(ADR-012; roadmap #21, #22, #10, #11). ⚠ **Output changes:**
- every Babylonian date moves 184 days later;
- every precessional-age position moves 50 years earlier;
- every solar longitude and declination changes;
- every rod-numeral rendering with a digit in a tens, thousands or higher odd place changes.

Store-and-compare consumers must re-baseline these. 35 suites: 2,300 assertions (was 2,284),
plus 40 in `tests/foundation.tcyr`, 0 failed.

### Fixed

- ⚠ **The Babylonian epoch is 1 Nisannu SE 1 = 3 April 311 BCE** (#21).
  - **Before:** `BABYLONIAN_EPOCH_JDN` was 1607738.5, the midnight starting 1 October 312 BCE.
    That is the Macedonian autumn epoch, though its own comment said 3 April 311 BCE.
  - **Why it matters:** the calendar's months start at Nisannu, a spring month, so
    `babylonian_to_jdn(SE 1, Nisannu, 1)` fell in October.
  - **Now:** the constant is 1607922.5, the midnight starting 3 April 311 BCE (Julian),
    which is the Babylonian reckoning of the Seleucid Era (Parker & Dubberstein 1956). Every
    Babylonian date moves 184 days later.
- ⚠ **The Younger Dryas anchor is 12,800 cal BP, counted from 1950** (#22).
  - **Before:** `YOUNGER_DRYAS_JDN` counted 12,800 Julian years back from J2000.0, while
    `YOUNGER_DRYAS_BP` (12,800) counts from 1950, as BP does (Stuiver & Polach 1977). The
    two named instants 50 years apart.
  - **Now:** `YOUNGER_DRYAS_JDN` = `bp_to_jdn(12800)` = −2241917.5, about 10,850 BCE. Kennett
    et al. (PNAS 2015) date the boundary to 12,835–12,735 cal BP, which brackets it.
  - **Effect:** the precessional-age model starts Leo there, so every age position moves 50
    years and the vernal-point longitude moves 0.694°. Pisces now runs to about 2110 CE.
- ⚠ **`solar_longitude` and `solar_declination` use Meeus ch. 25 in full** (#10).
  - **Added terms:** the T² terms of L0 and M, the three-term equation of centre with its T
    terms, and the aberration and nutation corrections (25.8). The longitude is now apparent,
    and the declination uses the apparent obliquity.
  - **Checked against JPL Horizons (DE441)** at 60 instants from 3001 BCE to 3001 CE:
    - 1000 BCE–3000 CE: longitude error at most 0.007° (was 0.38°), declination at most
      0.003° (was 0.15°);
    - back to 3000 BCE: at most 0.046° (was 0.86°) and 0.013° (was 0.32°).
  - It reproduces Meeus Example 25.a.
- ⚠ **`to_unicode_rods` alternates vertical and horizontal rods by place** (#11).
  - This is the Sunzi Suanjing's rule (一縱十橫，百立千僵): units, hundreds and ten-thousands
    are vertical, from varna's set; tens and thousands are horizontal, the nine U+1D369–71
    glyphs, which sankhya now carries.
  - 42 is 𝍬𝍡, not 𝍣𝍡. Until 3.3.3 every place was vertical.

### Added

- **Tests pinning each correction to an outside value:**
  - `babylonian`: SE 1 Nisannu 1 is JD 1607922.5.
  - `epoch`: the YD JDN and BP name one instant.
  - `astro`: Meeus 25.a and five Horizons instants.
  - `chinese`: 42, 1234, 10 and 90000 in rods.
  - Against 3.3.2's code these fail 3, 4, 5 and 3 assertions respectively.
- **ADR-012** records the four corrections and their evidence. ADR-003 notes the new anchor.
- **Roadmap #23:** varna could carry the horizontal rod glyphs, so sankhya could drop its own
  table.

### Performance

- **`astro/heliacal_rising_sirius` is 7 % slower** (260 → 280 µs, +7.3 % and +7.6 % in two
  interleaved 9-round A/B passes against 3.3.2, DCE bench binaries, medians). The search
  evaluates the Sun for every day it scans, and the full Meeus form adds a sin 3M term, the
  node Ω and the T terms. That is the price of the accuracy gain.
- **Every other row is within noise.** The suite total moved +1.8 % and +2.1 %, almost all
  of it the heliacal bench.
- **The 3.3.3 rows in `bench-history.csv` are clean.** They were recorded at load 1.9, carry
  `caae0fe`, and were recorded before the 3.3.3 commit.

### Verified

- **Every changed dump line traces to a correction.** Of 1,771 lines in the first dump, 252
  differ from 3.3.0–3.3.2:
  - 45 `slon` and 45 `sdec` lines (#10);
  - 44 `correlate` lines, where only the `precessional_age` field differs (+50 years into
    the age, −0.694°; #22);
  - 118 `rod` lines, every value of 10 or more except 100–109, whose non-zero digits all sit
    in vertical places (#11).

  The second dump (6,660 lines) is byte-identical. No dump line shows a Babylonian date; the
  new tests cover #21.
- **All suites pass when built with `CYRIUS_DCE=1`** (2,340 assertions), and under
  `cyrius test --bounds`. The fuzz harness passes, and lint, fmt and `cyrdoc --check` are
  clean.

## [3.3.2] — 2026-12-01

**Accuracy is the oracle; errors gain display text and JSON; CI gains audit, coverage and
dependency-policy gates.** The docs now say plainly that a value is checked against its
primary source, and that the Rust 2.0.0 crate set only the port's functional scope. Roadmap
#8, #17, #19 and #20 are done. #13 and #14 are dropped, because they asked only to copy
serde's and Rust's formatting. Both output dumps are byte-identical to 3.3.1.
35 suites: 2,284 assertions (was 2,265), plus 40 in `tests/foundation.tcyr` (was 31), 0 failed.

### Added

- **`sk_err_to_str(e)`** (`error.cyr`): display text for an error, `"<kind>: <message>"`.
  - The kinds are invalid date, invalid base, invalid fraction, overflow, computation error
    and deserialize error, e.g. `"invalid date: day 0 out of range for January 2024 (max 31)"`.
  - It writes the kind alone when there is no message, and `"error"` for an unknown code.
- **`serial_error.cyr`: errors as JSON** (roadmap #17).
  - `sk_err_to_json(e)` writes the serial layer's tagged form for an enum that carries data,
    `{"InvalidDate":"…"}`, with `""` for a missing message.
  - `sk_err_from_json(v)` returns `Ok(SkErr)` or `Err(SKE_DESERIALIZE)`, with the same
    checks as every other decoder.
  - Also new: `sk_err_eq`, `sk_err_kind_name` and `sk_err_kind_names`.
  - `integration.tcyr` used to test a codec it defined itself. It now uses the library's.
- **`scripts/dep-policy.sh`: the dependency policy** (roadmap #20), run in CI after
  `cyrius deps`.
  - Includes must pass `cyrius deny` and `cyrius vet`, and only `src/lib.cyr` may have an
    include line.
  - Every `[deps.*]` must be a first-party git repository pinned to a release tag, with no
    `path` or `branch`, and commit-pinned in `cyrius.lock`.
  - Each dep's licence at that tag must be on the allow-list.
  - It was tested against planted violations: a foreign URL, a branch, a path override, an
    include in a module, a `..` include and a missing lock pin. It caught all of them.
- **CI runs `cyrius audit`** (roadmap #8). That brings fmt, lint and docs to `tests/`, which
  CI's own steps cover only for `src/`.
- **CI gates execution coverage at 90 %** (roadmap #19), with
  `cyrius coverage --exec --min 90`. Coverage is 95 % now: 696 of 732 `src/` functions are
  entered by some suite.
- **A "### Errors" example in `docs/guides/usage.md`**, compiled by `usage_examples.tcyr`.

### Changed

- **Docs: accuracy against primary sources is the correctness bar.**
  - CLAUDE.md, CONTRIBUTING, getting-started, README, `state.md`, the overview and ADR-011
    had called the Rust "the parity oracle" and required ported behaviour to match it.
  - Rust parity was functional only: every capability carried over.
  - The Rust shows what a function is for. It is not a reference for values, messages or
    formats.
  - ADR-011 carries the amendment.
- **Roadmap: #13 and #14 dropped.** They asked to refuse escaped strings in borrowed-string
  fields, as serde_json did, and to print every digit in error messages, as Rust's `Display`
  did. ADR-011's table records both as accepted differences.
- **Roadmap: #9–#12, #15 and #17 reworded** as accuracy or functionality questions, not as
  differences from the Rust.

### Performance

- **Flat.** Two interleaved 9-round A/B passes against 3.3.1 (DCE bench binaries, medians):
  the suite total moved +0.3 % and +0.1 %, and no row moved more than 2.3 % in either pass.
  The rows that drifted 1–2 % in both passes (`roman/roundtrip_3999`, `greek/isopsephy`,
  `mayan/find_calendar_round_full`) run no code that changed. Only the error codec and CI
  are new.
- **The 3.3.2 rows in `bench-history.csv` are clean.** They were recorded at load 2, with
  `serial/mcd_json_roundtrip` at 619 µs, in line with the A/B. They carry `3140b05`, because
  they were recorded before the 3.3.2 commit.

### Verified

- **Both output dumps (1,771 and 6,660 lines) are byte-identical to 3.3.0 and 3.3.1.**
- **All suites pass when built with `CYRIUS_DCE=1`** (2,324 assertions), and under
  `cyrius test --bounds`.
- **The fuzz harness passes.** It now also feeds random JSON to `sk_err_from_json`.
- **All the new gates are clean:** `cyrius audit` exits 0, execution coverage passes its
  gate at 95 %, and `./scripts/dep-policy.sh` is clean.

## [3.3.1] — 2026-12-01

**`rust-old/` is retired, and two parity gaps found on the way out are closed** (ADR-011).
`rust-old/` was byte-identical to the crate at the `2.0.0` tag, so the parity oracle is now
read from there: `git show 2.0.0:src/<module>.rs`. A parity audit found that every Rust
public item (307), test (418), data table and example has a Cyrius counterpart, and that
nothing outside the directory read it.

The two sankhya-side gaps it found are fixed. `chinese_remainder` now solves systems with a
moduli product up to 2^128 − 1, as Rust's u128 did (#16), and the inputs ADR-007 had missed
no longer give a garbage `Ok` or abort (#18). The docs sweep leaves the roadmap with open
items only. Both output dumps (8,431 lines) are byte-identical to 3.3.0; only the inputs the
fixes target give different results.

35 suites: 2,265 assertions (was 2,179), plus 31 in `tests/foundation.tcyr` (was 22),
0 failed.

### Fixed

- **`chinese_remainder` solves systems past the 2^62 product bound** (roadmap #16).
  - **Before:** it returned None once the product of the moduli passed 2^62. The Rust's u128
    solved any system with a product up to 2^128 − 1.
  - **Now:** it merges the congruences one at a time with an overflow-free `_mulmod`, exact
    for any modulus below 2^63. Once the product passes i64, it is kept in 16-bit limbs, so
    the function returns None exactly where Rust's `checked_mul` did.
  - **Results:** every answer is exact. An answer past 2^63 − 1 is None, because i64 cannot
    hold it; Rust's u64 could, up to 2^64 − 1 (ADR-011).
  - **Checked:** it agrees with Python's exact integers on 4,009 random systems, 1,101 of
    them solvable.
  - `mod_inverse` no longer overflows for a modulus above 2^62.
- **Inputs the Rust types ruled out, the cases ADR-007 had missed** (roadmap #18):
  - `babnum_from_value` and `cuneiform_digit`: a negative digit is now `Err(InvalidBase)`
    with the Rust's "out of range 0..60" message. They returned `Ok{tens 0, units -5}` and a
    blank glyph.
  - `to_greek_numeral`: a negative n is `Err(InvalidBase)` ("negative number has no Greek
    numeral representation"). It was `Ok("")`.
  - `meru_prastara`: a negative row count is `Err(InvalidBase)`. It was `Ok([[1]])`.
  - `sothic_drift`: a negative count is that many years before the epoch. `rem_euclid` puts
    it in the previous cycle, so the result stays in 0..365.25, as `sothic_position` already
    did for pre-epoch dates. −4 gave −1.0 and now gives 364.25.
  - A StarName code outside 0..19 aborted in `vec_get`. Now `star`, `star_j2000` and
    `star_position_at` return 0. `heliacal_rising` and `star_rise_azimuth` return
    `Err(Computation)`, "unknown star code N (expected 0..19)".
  - `katapayadi_encode`, `katapayadi_encode_devanagari` and `to_devanagari_digits` have no
    error path, so they stay total. Their `""` for a negative n is now documented and tested;
    no valid n gives an empty string.
- **`correlate`'s context year at an exact half year.** The year came from the stdlib
  `f64_round`, which rounds halves to even, where the Rust's `year.round()` rounds them away
  from zero. At Julian year −2560.5, for example, the itihas eras, civilizations and events were
  looked up for −2560 instead of −2561. The new `f64_round_half_away(x)` in `f64_util` is
  Rust's `f64::round`. Only dates that fall on an exact n.5 Julian year change.

### Added

- **`f64_round_half_away(x)`**: rounds to the nearest integer with halves away from zero.
- **`star_code_valid(name)`**: 1 for a StarName code in the catalog (0..19), else 0.
- **ADR-011.** It retires `rust-old/` and records every divergence from the Rust that no
  earlier ADR did. Some are accepted. The rest are on the roadmap as #16 (the CRT range), #17
  (`SankhyaError` text and JSON) and #18 (the remaining ADR-007 gaps). The audit also turned
  up two accuracy questions that the Rust shares, now #21 and #22:
  - `BABYLONIAN_EPOCH_JDN` is 1 Oct 312 BCE, but its doc says 3 Apr 311 BCE.
  - The two Younger Dryas anchors sit 50 years apart.
- **Every Rust example is now in `docs/guides/usage.md`.** New sections cover Egyptian
  fractions and the Sothic cycle, Vedic mathematics, Chinese mathematics, Islamic algebra and
  the Hijri calendar, plus the epoch cycle periods. `usage_examples.tcyr` checks each of them
  (75 assertions, was 37).
- **The Rust module docs are in the `src/<module>.cyr` headers.** That is 530 comment lines
  and 83 inline glosses: the historical context, the primary-source citations, and the
  meanings of enum variants and constants. These comments existed only in the Rust. The
  edits are comments only, and every binary is byte-identical. Where the Rust prose was
  wrong, the port corrects it instead of copying it:
  - The 1°/72-year rate is not in Almagest VII.2, which gives 1° per century.
  - The Shang used the sexagenary cycle for days, not years.
  - Aryabhata's π is not in Katapayadi.
  - The ADR-008 values (Hebrew epoch, Aztec correlation) appear in their corrected form.
  - Contested claims (the Seven Sages convergence, the 72 / 36 × 720 encodings) are
    attributed to their authors rather than stated as fact.

### Changed

- **Tests:**
  - `adversarial` again checks that `precessional_age(f64::MAX / 2)` lies in [0, 360), as the
    Rust did. The port had weakened it to a finiteness check.
  - `integration` checks the lengths of `reciprocal(3)` and `reciprocal(4)`.
  - `epoch` pins the half-year rounding.
  - `foundation` tests `f64_round_half_away`.
- **CI runs `tests/foundation.tcyr` and `tests/sankhya.tcyr`.** Both sit outside `tests/tcyr/`,
  so `cyrius test tests/tcyr` never ran them.
- **Docs:**
  - **Pointed at the `2.0.0` tag instead of `rust-old/`:** CLAUDE.md, CONTRIBUTING.md and
    getting-started.md (the oracle rules), README, SECURITY.md, `state.md`, the architecture
    overview, ADR-008, and the provenance comments in `src/` and `tests/` (now `Rust 2.0.0
    src/<module>.rs`).
  - **The roadmap lists open work only.** The finished sections and the port-coverage table
    are gone, and the open backlog is one numbered table, with #16 to #20 new.
  - **Stale counts and versions fixed:**
    - CONTRIBUTING said 18 benches and 32 suites.
    - The overview named toolchain 6.4.69 and 3.0.0 counts, and listed ADRs only up to 005.
    - The usage guide claimed every module constant fills itself in on first use. The
      functions do; the f64 globals read 0 until their module initialises.
  - **`benchmarks-rust-v-cyrius.md` is marked as a 3.0.0 snapshot.** Its "comparable in
    intent" note is corrected: a criterion time covers N ops, and a Cyrius time covers one.
- **`.gitignore`** drops the Rust-era entries (`target/`, criterion, proptest, cargo-vet,
  tarpaulin).

### Removed

- **`rust-old/`**, the in-tree copy of the Rust 2.0.0 crate. The same files are at tag `2.0.0`.

### Performance

- **Two interleaved 9-round A/B passes** against 3.3.0, using DCE bench binaries and comparing
  medians.
  - **`chinese/chinese_remainder_100` is 21 % faster:** 296 → 235 ns, then 307 → 244 ns.
    `_addmod`'s compare-and-subtract replaces a modulo in every doubling step.
  - **Every other row is within noise.** The suite total moved −0.2 % and +0.8 %.
  - `babylonian/to_cuneiform` moved +1.5 % and +3.2 %, inside or near its control spread;
    `cuneiform_digit` gained one comparison per digit.
- **The 3.3.1 rows in `bench-history.csv` read high.** They were recorded under load 5.7,
  with other builds and a 16.8 GB test running on the host; `serial/mcd_json_roundtrip`
  shows 702 µs there, against 619–654 µs in the A/B. The A/B is the comparison to trust;
  re-run `./scripts/bench-history.sh` on a quiet host for clean absolute numbers.
- **The rows carry `112bdf2`**, because they were recorded before the 3.3.1 commit.

### Verified

- **Both output dumps (1,771 and 6,660 lines) are byte-identical to 3.3.0.** They were
  rebuilt from the `3.3.0` tag and from the working tree.
- **`chinese_remainder` was cross-checked against an exact Python model of the Rust's
  semantics** on 4,009 random systems: 2 to 5 congruences, moduli of 8 to 63 bits, 1,101 of
  them solvable. Every result agrees.
- **The new tests fail on 3.3.0's code:** 4 of the CRT cases, 3 of the `sothic_drift` cases,
  and the error checks in the babylonian, greek and vedic suites.
- **All 35 suites, `tests/foundation.tcyr` and `tests/sankhya.tcyr` pass, also when built
  with `CYRIUS_DCE=1`** (2,296 assertions).
- The suite passes under `cyrius test --bounds`, and the fuzz harness passes.
- lint, fmt and `cyrdoc --check` are clean for every `src/` and `tests/` file.

## [3.3.0] — 2026-11-20

**A `MultiCalendarDate` round-trips its itihas and avatara context in full** (roadmap #3,
ADR-010). The context now decodes through itihas 2.7.0's and avatara 2.17.0's own decoders.
⚠ **Output change:** `saptarishi_profiles` is written as serde's `[name, profile]` tuples
carrying the whole profile; no other encoded byte changes. 35 suites and
`tests/foundation.tcyr`: 2,201 assertions, 0 failed.

### Fixed

- ⚠ **Re-encoding a decoded `MultiCalendarDate` crashed** (exit 139) when its context was not
  empty. The crash came with 3.2.0. The decoder filled the eras, civilizations, events and
  Saptarishi vecs with raw bayan nodes, and `era_to_json` read a node as an itihas record.
  Those vecs now hold real records.

### Changed

- ⚠ **`saptarishi_profiles` is serde's `Vec<(String, ArchetypeProfile)>`:**
  `[["Kashyapa",{profile}], …]`. Each profile is complete: the identity fields, the 15 trait
  weights, the 14 emphasis weights, the five classifications, both texts and `domain`. The
  shape is avatara's `profile_to_json_into`, which is the Rust avatara 1.0.1 serde shape
  plus `domain`, a field that exists only in the Cyrius avatara. Through 3.2.0 each entry was
  `{name, tradition, description}`.
- **`multi_calendar_date_from_json` decodes every context element.**
  - Eras, civilizations and events go through itihas's `era_from_json`, `civ_from_json` and
    `event_from_json`.
  - Each Saptarishi tuple goes through avatara's `profile_from_json`.
  - An error inside the context carries itihas's or avatara's message unchanged, as
    `SKE_DESERIALIZE`.
  - A tuple is checked as serde checks one: a non-array is `invalid type: …, expected a tuple
    of size 2`, too short is `invalid length n, expected a tuple of size 2`, and a third
    element is `trailing characters`.
  - A name holding U+0000 is refused, because the pair stores it as a C string.
- **`multi_calendar_date_eq` compares every field of every context record.** Through 3.2.0 it
  compared only the four element counts. itihas strings are compared by content, and profiles
  through avatara's `profile_eq`, with f64 weights compared by bit pattern.
- **The eras, civilizations and events keep itihas's Cyrius shape**, unchanged from 3.0: integer
  enum codes, `founded`/`ended`, and `;`-joined `traits`/`language`. The Rust 1.x serde shape
  differed. ADR-010 records why this stays with itihas.
- **Tests:** `serial_epoch` has 243 assertions (was 197).
  - `test_de_context` checks every forwarded itihas and avatara message and each tuple error.
  - `test_mcd_roundtrip_sweep` round-trips 101 `correlate` dates from 4000 BCE to 2100 CE.
    Every one re-encodes byte for byte and is equal under `multi_calendar_date_eq`, and
    together they decode more than 500 itihas records.

### Dependencies

- **itihas 2.6.2 → 2.7.0** (`era_from_json`, `civ_from_json`, `event_from_json`).
- **avatara 2.16.1 → 2.17.0.** `[deps.avatara]` modules change from `dist/avatara.cyr` to
  `dist/avatara-json.cyr`, which is the engine plus the ArchetypeProfile JSON codec
  (avatara ADR-011). That bundle's bayan calls resolve against the `bayan` stdlib monolith
  already in `[deps].stdlib`, so sankhya gains no dependency.
- **Consumers:** `dist/sankhya.cyr` now calls avatara's `profile_to_json_into`,
  `profile_from_json` and `profile_eq`. A consumer that pins its own `[deps.avatara]` must take
  `dist/avatara-json.cyr` at 2.17.0 or later. A consumer that relies on sankhya's pin gets it
  transitively.
- **Unchanged:** the itihas/avatara `xalloc` duplicate warning (`dist/avatara-json.cyr` defines
  it too), and the bayan monolith, because itihas 2.7.0's sidecar still names `bayan`.

### Performance

- **`serial/mcd_json_roundtrip` is about 4.3× slower, because its JSON is 3.4× larger.** At
  JDN 584283 the document grows from 3,137 to 10,603 B, since each of the seven profiles now
  carries its long texts. Measured on that date:

  | Phase | 3.2.0 | 3.3.0 |
  |---|---|---|
  | Encode | 73 µs | 316 µs |
  | bayan parse | 63 µs | 238 µs |
  | Decode | 6.5 µs | 51 µs |

  Most of the encode time is avatara's profile writer, and about half of that is bayan's
  float formatter. Parse time grows with the byte count. That is the price of a lossless round
  trip.
- **Two interleaved A/B passes against 3.2.0.** Each ran 9 rounds of DCE bench binaries,
  comparing medians, at load 2.0–2.7 on 16 threads.
  - `serial/mcd_json_roundtrip`: 142.6 → 615.6 µs (+332 %) in one pass and 144.4 → 619.4 µs
    (+329 %) in the other.
  - No other row moved more than 4.1 % in either pass, and no other move repeated beyond the
    control spread. The largest was `astro/precession_1000`, +1.3 % then +4.1 %, and nothing in
    `astro` changed.
- **The 3.3.0 rows in `bench-history.csv` carry `e3fda98`**, because they were recorded before
  the 3.3.0 commit.
- **Binary size:** the DCE smoke binary grows 1,624 B (857,408 → 859,032), and the non-DCE
  binary 34,392 B.

### Verified

- **Encoding is unchanged apart from Saptarishi.** Both output dumps (1,771 and 6,660 lines)
  were rebuilt against the released tags. The second is byte-identical to 3.2.0. In the first,
  44 of the 45 `correlate` lines differ, and each of them is identical to 3.2.0 outside its
  `saptarishi_profiles` array.
- **The released bundles were checked against the code tested before release.** The itihas
  2.7.0 and avatara 2.17.0 bundles differ from the local checkouts this change was first
  verified against only in their `# Version:` header.
- **All 35 suites and `tests/foundation.tcyr` pass when each is built with `CYRIUS_DCE=1`**
  (2,201 assertions). The suite also passes under `cyrius test --bounds`, and the fuzz harness
  passes. lint, fmt and `cyrdoc --check` are clean for every `src/*.cyr` and the changed suite.

## [3.2.0] — 2026-11-19

**Every `<type>_from_json` returns a Result, as serde_json::from_str did** (ADR-009). ⚠
**Breaking:** the return type of all 60 decoders changes, so strict SemVer would call this
4.0.0. It ships as 3.2.0 by choice; no repository in the workspace calls these decoders.
Encoding output and every domain result are byte-identical to 3.1.3. 35 suites and
`tests/foundation.tcyr`: 2,155 assertions, 0 failed.

### Changed

- ⚠ **`<type>_from_json(v)` returns `Ok(value)` or `Err(SkErr{SKE_DESERIALIZE, msg})`**, in all 15
  serial modules. Callers bind the pair, `var t, v = gregorian_date_from_json(node);`. A
  single-variable bind is a compile error in cyrius ≥ 6.6, so a stale call site fails at its own
  line.

  One case does compile and is wrong: a decoder passed straight as an argument,
  `x_eq(a, x_from_json(n))`. The argument receives only the tag, so the comparison silently
  uses the wrong value. Bind first.
- **Decoding follows serde's derive for the Rust type:**
  - **Structs** must be JSON objects with every non-`Option` field present. Unknown keys are
    ignored.
  - **Integers** must be JSON integers in the Rust field's range (`u8`, `u32`, `i64`, …). A
    float is the wrong type, even `1.0`.
  - **f64** accepts integers and floats. `null` is an Err, as it is for serde_json, which writes
    NaN as `null`.
  - **Option** is `None` when missing or `null`. **Unit enums** are their variant name.
    **Enums with data** are externally tagged objects with exactly one key. **Tuples** are
    fixed-length arrays.
  - **No domain validation:** a Gregorian day of 40 decodes, and `gregorian_to_jdn` rejects
    it.
- **Messages are serde's:**
  - `missing field \`month\``
  - `unknown variant \`Foo\`, expected one of \`January\`, \`February\`, …` (with serde's one-,
    two- and many-variant forms)
  - `invalid type: floating point \`1.5\`, expected u8`
  - `invalid value: integer \`-5\`, expected u8`
  - `invalid length 2, expected a tuple of size 3`
  - `invalid value: map, expected map with a single key`

  serde_json's ` at line L column C` suffix is absent, because bayan's value tree keeps no
  positions. `&'static str` fields (star names, decan names, Antikythera cycles) report
  serde's "expected a borrowed string" and, unlike serde_json, accept a string with escapes.
- **New error code `SKE_DESERIALIZE` (6).** The Rust's decode errors were `serde_json::Error`, not
  a `SankhyaError` variant.
- **New helpers in `serial_util.cyr`:** `sk_de_struct`, `sk_de_field`, `sk_de_int(_field)`,
  `sk_de_f64(_field)`, `sk_de_str(_field)`, `sk_de_bool(_field)`, `sk_de_seq(_field)`,
  `sk_de_opt_field`, `sk_de_variant(_field)`, `sk_de_tagged`, `sk_de_unknown_variant`,
  `sk_de_invalid_type`, `sk_de_fail` and `sk_de_parse`, with the `SK_U8_MAX` … `SK_I64_MAX` range
  constants. A decoder is a short chain of `?`, so a nested field's error propagates unchanged.
- ⚠ **`alignmenttarget_from_json`** used to return a `(target, starcode)` register pair. It now
  returns `Ok` of an AlignmentTarget value record (`alignmenttarget_new`, `atv_target`,
  `atv_star`), because a Result cannot also carry two values. It accepts exactly what
  `alignmenttarget_to_json` writes, plus serde_json's `{"EquinoxSunrise":null}` form.
- **Removed `sk_json_v_str`** (added in 3.1.3 for the lenient decoders; no callers remain). New
  public `aljabr_form_names()`.
- **MultiCalendarDate:** the itihas and avatara context arrays are required fields, as in the Rust
  (always-on features), and must be JSON arrays. Their elements are still not reconstructed
  (roadmap #3). `sothic_position` decodes as serde's 3-tuple `(i32, u32, f64)`.
- **Tests:**
  - Every `serial_<module>` suite now checks serde-parity errors (missing field, wrong type,
    out-of-range integer, unknown variant) with exact messages: 197 assertions in
    `serial_epoch` (was 45), 125 in `serial_astro` (was 28), and so on.
  - `serial_malformed` checks the contract on all 59 decoders × 17 hostile inputs: every Err
    carries `SKE_DESERIALIZE` and a message, and every Ok re-serializes.
  - The fuzz harness checks each decode Err's code and message.
  - `usage_examples` and `docs/guides/usage.md` show the new form.

### Performance

- **Flat.** Interleaved A/B over 9 rounds against 3.1.3 (DCE bench binaries), comparing
  medians, twice, at load 2.3–3.0 on 16 threads: suite total −0.2 % and +0.0 %, and no row moved
  more than 2.5 % in either run. `serial/mcd_json_roundtrip`, the one bench that decodes, moved
  −0.3 % and −0.0 %: the type checks are cheap, and a message is only built on the error path.
- **The 3.2.0 rows in `bench-history.csv` carry `7824a40`** because they were recorded before the
  3.2.0 commit.

### Verified

- **Encoding is unchanged:** both output dumps (1,771 and 6,660 lines) are byte-identical to
  3.1.3.
- **All 35 suites and `tests/foundation.tcyr` pass when each is built with `CYRIUS_DCE=1`**
  (2,155 assertions). The suite also passes under `cyrius test --bounds`, the fuzz harness
  passes, and `cyrius audit` exits 0.

## [3.1.3] — 2026-11-18

**A P(-1) sweep: every public fn documented, a review against `rust-old/` and primary
sources, and the repairs it found.** No dependency moved; the cyrius pin stays at 6.7.18. 35
suites and `tests/foundation.tcyr`: 1,549 assertions, 0 failed. ⚠ **Outputs change** where the
Rust oracle was wrong (ADR-008) or accepted inputs its types ruled out (ADR-007). Every Hebrew
date moves by a day, and stored output should be re-baselined.

### Accuracy corrections (ADR-008)

Each is a place where the Rust oracle disagrees with the source its own doc cites, or with a
date anyone can look up. Each was confirmed with a check that does not reuse the questioned
formula, and each is pinned by a test against an external value.

- ⚠ **Hebrew dates were a day early.** The epoch offset was 347996; 1 Tishrei AM 1 (Mon 7 Oct
  3761 BCE Julian) is noon JDN 347998, so the offset is 347997 and `HEBREW_EPOCH_JDN` is 347997.5.
  The Rust put Rosh Hashana 5785 on Wed 2 Oct 2024, a weekday dehiyya Lo ADU forbids; it was Thu
  3 Oct, and 15 Nisan 5785 was 13 Apr 2025. A test checks that Rosh Hashana never falls on Sun,
  Wed or Fri for 5600..5900.
- ⚠ **Aztec correlation JDN 2275856 → 2276828.** The Rust's doc names 13 Aug 1521 (Julian), but
  2275856 is 15 Dec 1518. On 2276828 the GMT Tzolkin is 1 Chicchan, the serpent sign: 1 Coatl,
  as Caso has it.
- ⚠ **Persian: the last break year is 3178, not 2526** (jalaali-js, checked against 1.2.6).
  Leap years were wrong from 2521 AP, and from 2624 AP 30 Esfand and 1 Farvardin of the next
  year had the same JDN. A test checks continuity over the whole valid range, −61..3177 AP.
- ⚠ **Hijri years before the epoch.** `hijri_to_jdn` summed years from 1 upward, so year ≤ 0
  added nothing and no pre-epoch date round-tripped. Dershowitz & Reingold's closed form,
  `354(y−1) + floor((3+11y)/30)`, equals the old sum for every year ≥ 1 (checked over 1..3000),
  is right for year ≤ 0 (checked over −3000..0), and is O(1): year 1e10 took over 20 s.
- ⚠ **Precession uses Meeus eq. 21.2** (IAU 1976, Lieske 1977), in arcseconds as printed. The
  Rust's degree constants had the T coefficients, the t² terms and z's t³ term mixed up, about
  0.27° of error by 3000 BCE from J2000. Results match an independent Python evaluation of
  Meeus 21.2 and 21.4 to 1e-9°; Thuban sits at dec 88.79° in 3000 BCE.
- ⚠ **Horizontal azimuth.** Only the cosine term was divided by cos(alt)·cos(lat), so azimuth
  was exact only on the horizon: δ 20°, φ 40°, H 30° gave 224.05° where an east-north-up vector
  check gives 240.94°. It is now `atan2(−cos δ sin H, sin δ cos φ − cos δ sin φ cos H)`, which also
  needs no pole special case.
- ⚠ **`heliacal_rising` finds the morning rising.** It accepted the star east of the Sun, the
  evening sky, so Sirius from 30° N after J2000 came out on 6 June, near heliacal setting. It now
  requires the star west of the Sun and a day outside the window first, so a start date inside
  the window no longer returns day 0. Sirius rises in July. The arcus visionis model itself is
  unchanged and is about three weeks early (roadmap).
- ⚠ **The Long Count of a calendar date.** `correlate` truncated the JDN, so the midnight JDN that
  `convert()` passes read as the day before: Gregorian 21 Dec 2012 gave 12.19.19.17.19 while
  `convert(13.0.0.0.0)` gave 21 Dec 2012. It now takes the civil day, `floor(jdn + 0.5)`, as the
  Hebrew and Aztec conversions do, and both directions agree on 13.0.0.0.0.
- **Babylonian reciprocal table: 30 entries.** 75 (1,15 → 0;0,48) was the only regular number
  ≤ 81 missing.
- **Khayyam classifier:** x³ + bx = d now needs b > 0, as the Rust enum's docs say, so
  x³ = 15x + 4 is CubeEqualThingAndNumber. Only the label changes; the roots do not.
- **Solar mean anomaly 357.52811° → 357.52911°** (Meeus eq. 25.3); longitude moves by under
  3.5e-5°.

### Rust parity restored

- **New `f64_rem`**, an exact truncating remainder ported from musl's integer-only `fmod`. It
  matches C `fmod` bit for bit on 200,000 cases (raw bit patterns, NaN, ±Inf and subnormals
  included). Every `((x % m) + m) % m` wrap in `src/` uses it in place of the floor-based
  `f64_fmod`, which rounded and differed for many negative inputs.
- **Obliquity keeps Rust's association**, `(c·t)·t` rather than `c·(t·t)`.
- **Obliquity, GMST and LST now match the Rust formulas bit for bit** at all 45 sampled JDNs.
  3.1.2 missed one each, so the 3.0.3 "bit for bit" claim held only near J2000.

### Robustness: inputs the Rust types ruled out (ADR-007)

The Rust's `u8`/`u32`/`u64`, enums and serde bounded its inputs; Cyrius has only `i64`. These
values used to crash, hang or return a wrong `Ok`. They now return an `Err` where the function
has a `Result`, and otherwise stay total. Every input the Rust could receive behaves as before.

- **No crash on malformed JSON.** About 44 decoder sites read through the 0 that
  `bayan_json_v_str` returns for a missing or non-string field. They now get `""` (new
  `sk_json_v_str`), an unknown name decodes to −1, and every enum-name lookup renders −1 as `"?"`
  (new `sk_name_at`) instead of aborting. `serial_malformed.tcyr` runs all 59 decoders on 12
  hostile inputs and re-serializes each result.
- **Calendars:** a month outside the calendar's range or a day below 1 is `InvalidDate` in
  `gregorian_to_jdn`, `coptic_to_jdn`, `persian_to_jdn`, `hebrew_to_jdn`, `hijri_to_jdn` and
  `babylonian_to_jdn`. Before, month 12 aborted in `vec_get`, month −1 or day −5 returned a JDN,
  and Hijri month 12 read as Muharram. `calendar_to_jdn` and `convert` reject a null or unknown
  `CalendarDate`, which was read as a Long Count.
- **No hangs:** `correlate` rejects non-finite JDNs and |JDN| > 1e14, where it hung (and returned
  NaN fields for NaN). `jdn_to_coptic` takes its year from D&R's closed form and clamps the day
  count to ±2^52, where its one-year steps took 449 ms at 1e13 and never ended at 1e15.
  `jdn_to_hebrew` clamps to ±1e14, where the molad overflows.
- **Mayan:** `long_count_from_days(−1)`, `long_count_new(−1, …)` and
  `mayan_numeral_from_value(−3)` are `Err`. A negative vigesimal digit is `InvalidBase`, not
  `Overflow`. `tzolkin_from_days` and `haab_from_days` use `rem_euclid`, so pre-epoch days give
  in-range values instead of an abort in the name lookup.
- **Roman arithmetic is u32, as in Rust:** an operand below 0 or above `u32::MAX` is
  `InvalidBase` (`roman_add(−1, 5)` gave IV), and add/multiply overflow is `Overflow` with Rust's
  message ("Roman addition overflow: 4294967295 + 1"). A non-ASCII character in `from_roman` is
  reported whole; it was its last byte, which is invalid UTF-8.
- **Integer edge cases:** `i64::MIN / −1`, which trapped with SIGFPE, is unreachable in
  `greek_gcd`, `roman_divide`, `egyptian_divide` and `decompose`. gcd/lcm take magnitudes.
  `decompose(MAX, MAX−1)` is `Ok([1, MAX−1])` as in Rust: the ceil-div no longer wraps. Negative
  operands to `decompose`, `egyptian_divide`, `to_cuneiform`, `to_hieroglyphic` and
  `to_unicode_rods`, a negative sexagesimal digit, `babylonian_sqrt` iterations ≤ 0 and a
  negative CRT residue are rejected. `egyptian_multiply` loops on `!= 0`, so a negative operand
  (a u64 ≥ 2^63 to Rust) gives Rust's wrapped bits.
- **Non-finite f64:** `complete_the_square`, `solve_al_jabr` and `classify_khayyam_cubic` reject
  NaN/Inf coefficients instead of returning NaN roots. `next_sopdet_rising(NaN)` is an Err, as in
  Rust. `star_rise_azimuth` rejects NaN. `solstice_sunrise_azimuth` is finite beyond the polar
  circles (clamped; `monument_alignment` skips those latitudes, so its output is unchanged).
  `fibonacci_ratio` stays finite past n = 1474.
- **Smaller:** `katapayadi_decode` accepts 19 syllables, as the Rust's u64 did. A sieve too
  large for the heap returns an empty vec instead of writing through a null pointer. Error
  messages print f64 values as Rust's `Display` does (new `sk_f64_display`): "latitude 61.5",
  not "61".

### Changed

- **Logging is opt-in, as it was in Rust.** sakshi emits INFO to stderr by default, so every
  `convert()` and `monument_alignment()` printed a line, and the debug/trace sites formatted
  their fields on every call. All sites now go through `sk_log_level` / `sk_trace` /
  `sk_debug` / `sk_info` / `sk_log_kv` (`logging.cyr`), which do nothing until
  `sankhya_log_init` or `sankhya_log_init_level` runs.
- **Lazy module init:** `epoch_init()` and `babylonian_init()` are idempotent and called by the
  fns that read their constants. Without them, `bp_to_jdn(0)` returned 0, `precessional_age(J2000)`
  said Leo, and `saros_cycle` returned its input, all silently.
- **Documentation:** all 878 public fns in `src/` and `tests/` have a doc comment
  (`cyrdoc --check` reports 0 undocumented). The work was split across four writers on disjoint
  files, and all 39 rebuilt binaries were byte-identical to the baseline, which proves the pass
  changed no code. `docs/guides/usage.md` is rewritten for the 6.6 `Result` pair and real fn
  names, and `tests/tcyr/usage_examples.tcyr` compiles every sample in it. README's quick start
  is fixed the same way. The Persian algorithm is described as jalaali-js's breaks array, not a
  "2820-year cycle". ADR-007 and ADR-008 are new, and CLAUDE.md points to them.
- **`#must_use`** added to `sk_fail`, `sk_str_lower`, `sk_str_upper`, `sk_str_eq_lower`,
  `heliacal_rising`, `star_rise_azimuth` and `nikhilam_new`. Stale comments fixed in mayan,
  aztec, chinese, vedic and persian.
- **Tests:** three new suites. `serial_malformed` covers every decoder on hostile JSON,
  `lazy_init` makes no init calls and checks that logging is off, and `usage_examples` compiles
  the guide. Regression tests cover every repair above. `tests/sankhya.fcyr`, which was a no-op
  that could not fail, is now a 20,000-round xorshift fuzzer (malformed JSON, raw f64 JDNs with
  round-trip checks, Roman and Katapayadi strings) that exits 1 on a violation. **CI runs it.**
- **Benchmarks: 18 → 24.** New: `serial/mcd_json_roundtrip`, `mayan/find_calendar_round_full`,
  `astro/heliacal_rising_sirius`, `babylonian/to_cuneiform`, `greek/isopsephy` and
  `vedic/katapayadi_devanagari`.

### Performance

Interleaved A/B over 9 rounds against a control built from 3.1.2's code with the same
24-bench file (DCE), comparing medians, twice, at load 1.0–2.5 on 16 threads. Every row below
repeated in both runs:

| Bench | 3.1.2 | 3.1.3 | Change | Why |
|---|---|---|---|---|
| `mayan/find_calendar_round_full` | 709 µs | 3.4 µs | −99.5 % | 260-day stepping, no per-day records (~600 KB per call before) |
| `vedic/katapayadi_devanagari` | 18–19 µs | 1.06 µs | −94 % | varna's reverse map cached |
| `hebrew/jdn_roundtrip_100` | 2.49 µs | 1.13 µs | −54 % | year length only for Cheshvan/Kislev; no eager trace formatting |
| `coptic/jdn_roundtrip` | 93 ns | 67 ns | −28 % | closed-form year |
| `epoch/correlate` | 3.53 µs | 2.64 µs | −25 % | the Hebrew and Coptic gains, and no INFO/DEBUG emission by default |
| `epoch/convert_all_calendars` | 4.05–4.12 µs | 3.69 µs | −9 to −10 % | as above |
| `astro/heliacal_rising_sirius` | 195 µs | 253 µs | +30 % | the corrected search runs to the July rising, not 6 June, and checks the day before |
| `astro/precession_1000` | 546 ns | 565 ns | +3.5 % | Meeus 21.2's extra terms and the arcsecond conversion |
| `gregorian/jdn_roundtrip_1000` | 84 ns | 86 ns | +2.4 % | the new month-range check |

Everything else is within ±2 % (`roman/roundtrip_3999` +1 % and +2 %). Binary size: the
smoke test is unchanged at 857,408 B (DCE); the 24-bench binary is 8,976 B larger than
3.1.2's code built with the same bench file. The 3.1.3 rows in `bench-history.csv` carry
`fdf6969` because they were recorded before the 3.1.3 commit.

### Verified

- **Doc pass changed no code:** 39 binaries (34 suites, bench, smoke, fuzz, two dumps) were
  byte-identical before and after.
- **Every output difference from 3.1.2 is accounted for.** In the first dump (1,771 lines) the
  only lines that move are `correlate` (Hebrew by exactly one day at all 44 JDNs, both Aztec
  fields, and `precessional_age`, because the dump never calls `epoch_init`), azimuth,
  precession, solar longitude and declination (`SL_MA`), and one obliquity value (the
  association fix). In the second dump (6,660 lines) the only change is 1,508 Gregorian inputs
  with a day below 1, which used to return a JDN and now return an Err.
- **Correction to 3.1.2's notes.** Its second dump passed month index 12, which aborted after
  the first year, so the "Gregorian → JDN for years −5000 to 5000" check covered only part of
  year −5000. Rebuilt with months 0..11, it shows 3.1.1 and 3.1.2 byte-identical over all 6,660
  lines, which is what 3.1.2 claimed. Its `monument_alignment` lines also used a nonsense JDN
  (`f64_from` of an f64), which both versions computed alike.
- **All 35 suites and `tests/foundation.tcyr` pass when each is built with `CYRIUS_DCE=1`**
  (1,549 assertions). The suite also passes under `cyrius test --bounds`, and the fuzz harness
  passes.
- **`cyrius audit` exits 0** for the first time: fmt clean, lint clean, docs complete. Its
  "795 undocumented" was a cyrius miscount: the walkers share one directory list, so
  `tests/tcyr/` was counted three times. The real figure was 533, and the bug is recorded in
  the roadmap for cyrius.

## [3.1.2] — 2026-11-18

**varna 2.5.2 → 2.6.0, and the roadmap's open clean-up items closed.** The cyrius pin stays at
6.7.18, still the latest release, and itihas 2.6.2 and avatara 2.16.1 are still their latest tags.
Every `src/*.cyr` now lints with 0 warnings and passes `cyrius fmt --check`, and CI gates both.
Output is byte-identical to 3.1.1. 32 suites and `tests/foundation.tcyr`: 1,375 assertions, 0 failed.

### Fixed

- **`katapayadi_encode_devanagari` with varna 2.6.0.** varna 2.6.0 makes a Devanagari consonant's
  own IAST target bare: `क` maps to `"k"`, not `"ka"`. sankhya looked consonants up in the reverse
  map by the inherent-`a` syllable, as the Rust original did, so against 2.6.0 every non-zero digit
  came out as `?`. Zero was right only because it has a literal fallback. Two of the existing
  `vedic` tests caught it. The lookup now tries the bare consonant first and the syllable second,
  so the output is the same against either table, whichever varna a consumer's `[deps]` resolves.

### Changed

- **varna 2.5.2 → 2.6.0**, its latest tag. 2.5.3, 2.5.4 and 2.6.0 all pin cyrius 6.7.18.
  `lib/varna.cyr` is byte-equal to the tag's `dist/varna.cyr`, and its sidecar is unchanged
  (`result`, `hashmap`). sankhya calls varna's numeral systems and its Devanagari→IAST table.
  Of the breaking changes in these three releases, which mostly concern phoneme inventories, tones,
  phonotactics, transliteration and JSON, only the bare-consonant table reaches sankhya.
- ⚠ **DCE binaries grow by about 55 KB:** the smoke test 802,432 → 857,408 B, the bench
  993,544 → 1,048,528 B. All of it is varna's bundle, which grew from 346,930 to 599,119 B of source
  (allophone sets, phonotactic profiles, transliteration tables, a bibliography). 3.1.1's source
  built against varna 2.6.0 gives the same 857,408 B.
- **`cyrius.lock` regenerated from an empty `lib/`** (50 deps, 3 commit pins). Only varna's commit
  row and the `lib/varna.cyr` hash change. `cyrius deps --verify` reports 50 verified, and
  `cyrius deps --locked` is clean. Changing the tag alone is not enough: `cyrius deps` keeps
  varna@2.5.2's pin, fail-closed, until the lock is deleted.
- **`src/astro.cyr` calls `ganita_f64_asin` / `_acos` / `_atan2`** (13 calls) instead of the
  `f64_*` names ganita keeps as "deprecated alias, migration window only". The aliases forward to
  these functions, so nothing moves.
- **Long lines reflowed (roadmap #2).** The 36 lines over 120 columns, in astro (29), epoch (6)
  and mayan (1), are rewritten without changing behaviour:
  - the star catalog is one `_star_add` row per star;
  - long f64 chains are split into named terms. Every operand order and association is kept,
    including the precession products `(trig θ · cos δ₀) · cos(α₀ + ζ)`, which would change bits
    if regrouped;
  - the Seven Sages narratives are split with `str_cat`, since 6.7.18 has no adjacent-literal
    concatenation;
  - mayan's Calendar Round match is a nested `if`, with the same short-circuit order.
- **The 8 long lines in four test suites** (adversarial, mayan, serial_islamic, serial_mayan) are
  wrapped too, so `cyrius audit` now passes its fmt and lint steps across `src/` and `tests/`.
  Its docs step still fails, on 795 undocumented public fns, the same count as 3.1.1.
- **`src/gregorian.cyr` is fmt-clean.** `cyrfmt` re-indents the day-count continuation lines to
  4 columns, so the sum is now two statements. It is an integer sum, so wrapping arithmetic gives
  the same value in any grouping.
- **CI:** the lint gate no longer exempts line length, and a new step runs
  `cyrius fmt --check` on every `src/*.cyr`. Neither has run on GitHub yet; the first push will
  be their test.
- **Docs:** ADR-006 gains an addendum, and roadmap #1 is re-stated. Both had said Cyrius has no
  features system. It has had `optional` deps and a `[features]` table since 6.3.1, but a feature
  only controls dep resolution. It defines no `#ifdef` symbol, and transitive `[features]` tables
  are not read, so the deps stay always-on.

### Verified

- **Output is byte-identical to 3.1.1.** The first dump has 1,771 lines:
  - raw f64 bits for obliquity, Greenwich and local sidereal time, and solar longitude and
    declination at 45 JDNs;
  - all 20 catalog stars through ecliptic ↔ equatorial, horizontal and precession at three epochs;
  - `correlate` as full JSON at 45 JDNs;
  - cuneiform, hieroglyphic, rod, Greek, Devanagari-digit and both Katapayadi renderings for
    138 values, and isopsephy for 10 words.

  The second dump covers code the reflow touched that the first does not reach. It has 630 lines:
  all six Seven Sages traditions, 116 monument-alignment hits, 30 Calendar Round searches
  (invalid inputs included) and Gregorian → JDN for years −5000 to 5000. It was compared against
  3.1.1 built from its own tree and `lib/`. Every f64 bit is unchanged, so the bit-for-bit Rust
  match from 3.0.3 carries over.
- **7 new `vedic` assertions:** all ten Katapayadi consonants (9876543210 → ञ क ख ग घ ङ च छ ज झ),
  zero read from varna rather than the literal fallback, no `?` for 1–999, and the pre-2.6.0
  syllable keys through a hand-built map.
- **All 33 suites pass when each is built with `CYRIUS_DCE=1`** (1,375 assertions), the suite
  passes under `cyrius test --bounds tests/tcyr`, and `tests/sankhya.fcyr` passes.

### Performance

- **Flat overall.** Interleaved A/B over 9 rounds against a 3.1.1 control (DCE bench binaries),
  comparing medians, twice, at load 1.1–1.7 on 16 threads: suite total −0.3 % and −0.6 %.
  Two rows moved in both runs:
  - `roman/roundtrip_3999` is faster (−5.0 %, −5.2 %; spread ±1.6 % / ±3.1 %). roman's code did not
    change, so this is not attributed; varna's larger bundle shifts code layout.
  - `astro/precession_1000` is faster (−3.6 %, −3.4 %), the reflowed function, but the second run
    falls inside its ±3.6 % spread.

  `babylonian/sqrt_convergence` was +4.5 % in the first run and +1.8 % in the second, inside its spread.
- **The 3.1.2 rows in `bench-history.csv` carry `2dfbc43`** because they were recorded before the
  3.1.2 commit. Compare releases with the A/B above, not these single-sample rows.

### Still open

Re-checked at this release, all blocked upstream (details in the roadmap):

- **#1, optional deps:** waits on a link from features to `#ifdef` defines and on transitive
  feature resolution.
- **#3, epoch context `from_json`:** itihas 2.6.2 and avatara 2.16.1 define no `*_from_json`.
- **bayan-json:** itihas 2.6.2's sidecar still names the bayan monolith.
- **`xalloc`:** still defined in both the itihas and avatara bundles.
- **`cyrius audit`:** still exits 1, now on its docs step alone (795 undocumented public fns).
  This one is not blocked; it is just unstarted work.

## [3.1.1] — 2026-11-05

**cyrius 6.7.9 → 6.7.18, with the sibling deps at their latest tags.** No library source changed,
only the version string in `src/main.cyr`. Two things consumers can see do change: `correlate`'s
historical context, because itihas corrected its data, and binary size. 32 suites and
`tests/foundation.tcyr`: 1,368 assertions, 0 failed.

### Changed

- **Toolchain pin `cyrius` 6.7.9 → 6.7.18**, the latest release. 6.7.10–6.7.18 move a great deal of
  struct-value, vector, generic, `Str` and multi-value semantics. sankhya declares no `struct`,
  `impl`, generic, closure, typed pointer or tuple, and its only type annotations are two `Str`
  parameters of one fn, so most of that cannot reach it. What could reach it was checked at runtime
  (see *Verified*). The new refusals that fit this code (an enum without separators, a statement that
  is only a value builtin, trailing code after an `include`) do not occur: the tree compiles and lints.
- **Sibling deps move to their latest tags, each pinned to 6.7.18:** varna 2.5.0 → 2.5.2, itihas
  2.6.0 → 2.6.2, avatara 2.16.0 → 2.16.1. Each `lib/*.cyr` is byte-equal to its tag's `dist/` bundle.
  varna 2.5.2's new JSON is in `dist/varna-json.cyr`, which sankhya does not take, and its `-D MCP`
  break is outside the bundle sankhya does take.
- ⚠ **`correlate`'s historical context changes, because itihas 2.6.2 corrected its data.** Across the
  42 JDNs compared, Maya now ends in 1697 (was 1500), the Muisca Confederation in 1540 (was 1541) and
  the Renaissance in 1647 (was 1610), so a date around 1629 now lists both Maya and the Renaissance.
  Other itihas corrections reach `eras`, `civilizations` and `events` at dates not sampled: for
  example, two events are renamed, to "Peace of Westphalia" and "Launch of the iPhone". Re-baseline any
  stored `MultiCalendarDate` context. itihas's own CHANGELOG has the full list. sankhya's calls
  are unchanged, `eras_containing` is byte-identical between the tags, and no calendar field moved.
- ⚠ **DCE binaries grow by 282,328 B:** the smoke test 520,104 → 802,432 B, the bench 711,216 →
  993,544 B. `lib/bayan.cyr` now keeps Unicode tables that DCE cannot drop. In a program that does
  nothing else, bayan's surviving footprint goes from 27,096 B at 6.7.9 to 374,944 B at 6.7.18. sankhya
  uses only bayan's JSON layer, but it cannot take the thin `dist/bayan-json.cyr` profile, because
  itihas's sidecar and `# Requires` block name the monolith and both would define the same symbols.
  The fix starts upstream in itihas; the roadmap records it.
- **`cyrius.lock` regenerated from an empty `lib/`** (50 deps, 3 commit pins, a `cyrius 6.7.18` row). CI's
  `lib sync` then `deps` leaves it byte-identical. `cyrius deps` now prints a note that
  `lib/hashmap_fast.cyr` is outside the declared footprint, because `lib sync` vendors it and `deps`
  does not. It is harmless, and sankhya calls nothing in that file.
- **`dist/sankhya.deps` shrinks from 2 leaves to 1 (`ganita`)**, and the bundle's `# Requires` block
  drops `lib/math.cyr`. Both are `cyrius distlib` output; ganita brings `math` itself. The rest of the
  bundle changes only in its version line. A scratch consumer with a bare `[deps.sankhya]` and no
  stdlib list still resolves, compiles and runs.
- **GitHub Actions move to their latest majors:** `actions/checkout` v4 → v7 and
  `softprops/action-gh-release` v2 → v3, floating on the major tag as the siblings do. Both now run on
  Node 24. The workflows use neither `pull_request_target` nor `workflow_run`, which checkout v7
  restricts, and `release.yml`'s three inputs (`name`, `body_path`, `files`) are unchanged. These
  were not run locally, so the first push and the first tag are their test.

### Verified

- **Everything but that context is byte-identical to 3.1.0.** 921 of the 935 dumped lines match, and
  all 14 that differ are `correlate` lines whose only changes are the itihas fields above. Every f64
  bit is unchanged, so the bit-for-bit Rust match from 3.0.3 carries over.
- **JSON floats survive bayan's rewritten parser.** `bayan_f64_parse` now delegates to `f64_parse_n`,
  which tolerance-based tests would not catch if it shifted a value. 399,894 doubles (200,000
  pseudo-random bit patterns, skipping non-finite ones, and 200,000 three-decimal values) went through
  emit and parse with 0 mismatches. Results are byte-identical under both pins, including `-0.0`,
  the smallest subnormal and `DBL_MAX`.
- **All 33 suites pass when each is built with `CYRIUS_DCE=1`** (1,368 assertions), and the output dump
  is byte-identical to the non-DCE build. CI does not build the suites this way, and this is where
  the `sk_vec_sort` comparators reached through fn pointers run under DCE.
- **The suite passes under `cyrius test --bounds tests/tcyr`** (1,346 of 1,346).

### Performance

- **Flat overall.** Interleaved A/B over 9 rounds against a 6.7.9 control built from 3.1.0, comparing
  medians, twice, at load 1.3–1.6 on 16 threads: suite total −0.6 % and −2.0 %, with round-to-round
  spreads of ±2–4 %. `babylonian/sqrt_convergence` is faster in both runs (−2.9 %, −6.6 %).
  `roman/roundtrip_3999` is slower in both (+4.7 %, +2.2 %), around its ±3 % spread. Neither is attributed.
- **The 3.1.1 rows in `bench-history.csv` carry `85793bc`** because they were recorded before the
  3.1.1 commit. Compare releases with the A/B above, not these single-sample rows.

## [3.1.0] — 2026-11-05

**cyrius 6.6.20 → 6.7.9, with the sibling deps at the tags that pin it.** A minor release because
the toolchain crosses a language minor. No library source changed, only the version string in
`src/main.cyr`, and the API is the same. 32 suites and `tests/foundation.tcyr`: 1,368 assertions,
0 failed.

### Changed

- **Toolchain pin `cyrius` 6.6.20 → 6.7.9.** 6.7.x changes what some existing code means, not only
  what compiles, so a passing build proves little here. `src/` and `tests/` were swept for each
  construct the 6.7.0–6.7.9 migration notes name, with comments and strings stripped first. A
  fixture of planted cases confirmed the sweep finds them. None of the constructs below that change
  meaning occur:

  | since | change | in sankhya |
  |---|---|---|
  | 6.7.3 | a lone `!` was silently dropped (`if (!ok)` meant `if (ok)`); it is now an operator | no `!` outside `!=` |
  | 6.7.9 | unary `-` / `~` on a constant binds tighter than a following literal operator (`-K + 10` was 15, now 5) | none |
  | 6.7.8 | `*p` through a narrow `*T` reads the element width; signed slice elements read negative | no typed pointers, no slices |
  | 6.7.8–6.7.9 | a `for` step must assign a declared variable; stray tokens after it are refused | 9 loops, all `i = i + 1` |
  | 6.7.0–6.7.8 | `trait`, `const`, `true`, `false`, `do`, `dyn` reserved; an untyped `self` in an `impl` is `*T` | none used, no `impl` |
  | 6.7.9 | `f64_parse` goes through a strict front | all 160 calls take a literal `N.N` or `-N.N` |

- **Sibling deps move to the tags that pin 6.7.9:** varna 2.4.3 → 2.5.0, itihas 2.5.2 → 2.6.0,
  avatara 2.15.1 → 2.16.0. These are not the newest tags; varna 2.5.1, itihas 2.6.1–2.6.2 and avatara
  2.16.1 pin 6.7.18. Each `lib/*.cyr` is byte-equal to its tag's `dist/` bundle. itihas 2.6.0's
  breaking change is to its MCP failure shape, which is outside its default bundle, and sankhya
  calls nothing there.
- **`cyrius.lock` regenerated from an empty `lib/`** (42 deps, 3 commit pins, a `cyrius 6.7.9` row).
  A clean checkout leaves it byte-identical. `cyrius deps --verify` reports 42 verified, and
  `cyrius deps --locked` (new in 6.7.6) reports that `lib/` and the lock are exactly what the tags
  resolve.
- **`dist/sankhya.cyr` changes only in its version line**, and `dist/sankhya.deps` is unchanged. A
  scratch consumer with a bare `[deps.sankhya]` and no stdlib list still resolves, compiles and runs.
  ⚠ **Consumer note:** from 6.7.6 a `[deps.*]` entry with only a `path`, or with an absolute path, is
  refused by name. A local `path` must sit beside `git` / `tag` and takes effect only in local mode
  (`CYRIUS_LOCAL=1`).
- **`cyrius tests` → `cyrius test`** in CI, `CLAUDE.md`, `README.md`, `CONTRIBUTING.md` and the
  docs. The old spelling is a deprecated alias from 6.7.6 and is removed at 6.7.12.

### Verified

- **Output is byte-identical to 3.0.3.** A dump of 935 lines is the same under both pins: raw f64
  bits for the astro conversions, obliquity, sidereal time and solar position, `correlate` at 42 JDNs
  as full JSON with itihas and avatara context, and sampled cuneiform, hieroglyphic and Greek
  numerals. The bit-for-bit Rust match that 3.0.3 established for `obliquity_of_ecliptic` and
  `greenwich_sidereal_time` carries over.
- **The suite also passes under 6.7.8's opt-in bounds-checked mode** (`cyrius test --bounds
  tests/tcyr`): 1,346 of 1,346. That mode checks typed arrays and slices, which sankhya does not
  use, so it says little about the raw `load64` / `store64` accesses.

### Performance

- **Flat.** Interleaved A/B over 9 rounds against a 6.6.20 control built from 3.0.3, comparing
  medians, twice: suite total −0.7 % and +1.3 %, and every row within about 3 %, inside its round-to-round
  spread of ±4–7 %. Host load was 2–3.5 on 16 threads. An earlier run straight after a CI replay
  showed `epoch/correlate` at −8.8 % and `islamic/cubic_newton` at +4.1 %; neither repeated, so
  those were noise.
- **The 3.1.0 rows in `bench-history.csv` carry `d4282df`** because they were recorded before the
  3.1.0 commit. Compare releases with the A/B above, not these single-sample rows.

## [3.0.3] — 2026-11-05

**cyrius 6.6.11 → 6.6.20, with the sibling deps at the tags that pin it. Sidereal time and the
obliquity of the ecliptic now match Rust bit for bit.** 32 suites and `tests/foundation.tcyr`:
1,368 assertions, 0 failed.

### Changed

- **Toolchain pin `cyrius` 6.6.11 → 6.6.20.** Nothing in 6.6.12–6.6.20 turned into a compile
  error here: no declared `sizeof` / `mulh64` / `fncallN` / `f64_le` / `f64_ge` / `f64_trunc`, and
  no function-like `#define`. The source changes below remove warnings.
- **Sibling deps move to the tags that pin 6.6.20:** varna 2.4.1 → 2.4.3, itihas 2.5.0 → 2.5.2,
  avatara 2.14.8 → 2.15.1. These are not the newest tags; varna 2.5.x, itihas 2.6.x and avatara
  2.16.x pin the 6.7 line. Each `lib/*.cyr` is byte-equal to its tag's `dist/` bundle.
- **`cyrius.lock` regenerated from an empty `lib/`** (42 deps, 3 commit pins, a `cyrius 6.6.20`
  row). A clean checkout leaves it byte-identical, and `cyrius deps --verify` reports 42 verified.
- **`dist/sankhya.cyr` opens with a compile-verified `# Requires` block, and `dist/sankhya.deps`
  shrinks from 20 stdlib leaves to 2 (`math`, `ganita`).** Both are cyrius 6.6.18+ `distlib`
  output. The sidecar now names only what the bundle needs beyond its named deps; the rest arrive
  through the varna, itihas and avatara sidecars.
  ⚠ **Consumer note:** a project that calls a stdlib family itself and got it only through
  sankhya's old sidecar must now declare it in its own `[deps] stdlib`. The CLI prints a `hint:`
  naming the leaf. A scratch consumer with a bare `[deps.sankhya]` and no stdlib list resolves,
  compiles and runs.
- **`bayan_json_v_obj_get` → `bayan_json_v_obj_get_by_cstr`** at all 142 call sites (14 serial
  modules and `tests/tcyr/integration.tcyr`). bayan deprecated the old name, which added 140
  warnings to every build. Every key is a literal and the old name is a one-line wrapper around
  the new one, so behaviour is unchanged.
- **`f64_tan` is gone from `f64_util`; ganita's is used.** ganita 1.2.11 began exporting `f64_tan`,
  and from cyrius 6.6.20 a redefined fn binds every call to its last definition, so a consumer's
  include order would have chosen which tan ran. The module's rule is that only what neither the
  stdlib nor ganita provides lives there. `f64_tan` still resolves for consumers, because `ganita`
  is in the sidecar. ganita's is an fdlibm port and closer to Rust's libm-backed `f64::tan`: over
  17,999 angles in (−90°, 90°) it is exact against libm 96.03 % of the time with a worst case of
  1 ulp, against 67.79 % and 2 ulp for `sin / cos`.
- **CI, the release workflow and the docs run `cyrius lib sync` before `cyrius deps`**, the order
  the cyrius migration guide asks for from 6.6.17. Here both orders produce a byte-identical lock.
- **The documented dep versions are re-derived from `cyrius.lock`.** `README.md`,
  `docs/development/state.md` and `docs/architecture/overview.md` still named varna 2.1.0, itihas
  2.4.0 and avatara 2.9.0. ADR-006 now points at the manifest instead of naming tags. The roadmap's
  two "Moving the cyrius pin" sections described moves already made and are removed.

### Fixed

- **`obliquity_of_ecliptic` and `greenwich_sidereal_time` match Rust bit for bit.** Their constants
  come from `f64_parse`, which is correctly rounded since cyrius 6.6.13; before that some parsed one
  ulp off. Recomputing the `rust-old/` formulas in IEEE doubles at 40 dates spaced 18,251 days apart,
  including Rust's exact `%`, matches `obliquity_of_ecliptic` at 40 of 40 (0 of 40 before) and
  `greenwich_sidereal_time` at 40 of 40 (3 of 40 before). The sidereal-time error reached
  3.97e-9 hours, about 6e-8°, because `GMST_B` is multiplied by the day count. `greek_phi()` moves
  one ulp to `1.618033988749895`, the value the Rust literal parses to.
  ⚠ **Golden numbers:** values derived from these change too. `equatorial_to_horizontal` azimuth and
  altitude moved by up to about 1.2e-7° in the dates tested, and ecliptic and equatorial conversions
  by a few ulp (more near zero). Those paths use trig, so they were not checked bit for bit against
  Rust. Calendar and numeral output did not change: a bit-level dump under both pins is identical
  for `correlate` at 42 JDNs (full JSON, including itihas and avatara context) and for every
  cuneiform, hieroglyphic and Greek numeral sampled. JSON float text changes only where the value did.

### Performance

- **Flat, with one row faster.** Interleaved A/B over 9 rounds against a 6.6.11 control built from
  3.0.2, comparing medians: suite total −1.4 %, and every row within its ±3–5 % round-to-round
  spread except `epoch/correlate` at −13.8 %. That gain is not attributed.
- **`bench-history.csv` has its first rows:** the 6.6.11 control (`6.6.11@e8df3fa`) and this release.
  This release's 18 rows carry `e8df3fa` because they were recorded before the 3.0.3 commit.
  `benchmarks.md` is generated from them. Compare releases with the A/B above, not these
  single-sample rows.

## [3.0.2] — 2026-09-30

**cyrius 6.6.2 → 6.6.11; the CI bench is built with `CYRIUS_DCE=1` again.** No source change.

### Changed

- **Toolchain pin `cyrius` 6.6.2 → 6.6.11.** `cyrius.lock` re-locked (42 deps, the three
  sibling deps still commit-pinned at varna 2.4.1, itihas 2.5.0 and avatara 2.14.8). The
  re-vendor also picks up the aarch64 syscall peer's `SYS_UNLINKAT` 35 → 263 correction; a
  peer vendored before it made `sys_unlink` issue nanosleep on aarch64. Nothing in the
  6.6.3–6.6.11 releases turned into a compile error here: the tests, bench and `cyrius
  distlib` all build unchanged.
- `dist/sankhya.cyr` regenerated (version header only); `dist/sankhya.deps` unchanged.
- **The version and pin strings name 3.0.2 and 6.6.11.** `src/main.cyr` printed `sankhya 3.0.0`
  through 3.0.1, and `CLAUDE.md`, `README.md`, `CONTRIBUTING.md`, `docs/development/state.md`,
  `docs/development/roadmap.md` and `docs/guides/getting-started.md` still named 3.0.0 and the
  6.4.69 pin. The *Smoke test* CI step now requires the binary to print exactly
  `sankhya <VERSION> (cyrius port)`, so the literal cannot fall behind `VERSION` again.

### Fixed

- **The *Benchmarks* CI step builds with `CYRIUS_DCE=1` again**, and the workaround comment is
  gone. 3.0.1 dropped DCE there because cycc 6.6.2 emitted a PT_LOAD the code was never
  patched against: DCE shrank the code after the data segment's address was fixed, so global
  initialisation stored into unmapped memory and the DCE bench died with rc 139 and no
  output. cyrius 6.6.3 fixed it, and at the 6.6.11 pin the DCE bench runs to completion with
  rc 0 and the same output shape as the non-DCE build.

## [3.0.1] — 2026-09-11

**Migrated to the cyrius 6.6.x value form.** 34/34 test files, 0 failures.

### Changed — cyrius pin 6.4.69 → **6.6.2**

cyrius 6.6.0 flipped `Result` / `Option` / `Either` declared `: stack` to a value form — a payload
variant returns a `(tag, payload)` REGISTER PAIR and allocates nothing; `payload()` is gone. 6.6.2
is the repair release.

⚠ **Almost the entire migration surface lived in the test tree, not the build.** `src/main.cyr`
includes none of sankhya's 37 source files — the library is only ever compiled *through* its tests.
So `cyrius build` reported **zero errors** while 33 of 34 test files would not compile. Anyone
checking the build alone would have called this repo already migrated.

- `src/` — 9 declarations, **7 of them the propagation trap**: `if (is_err_result(r) == 1)
  { return r; }` returns the payload alone under the value form, so `Err` arrives as
  `is_err_result == 0` — an error that reads as SUCCESS. Highest trap density of the sweep.
  Affected `astro`, `babylonian`, `egyptian`, `epoch`, `persian`, `roman`.
- `tests/` — **209** declarations across 36 files.
- `tests/sankhya.bcyr` — the warm block reassigned `warm = correlate(...)` with no `var`. There is
  no `t, v = f();` reassignment form, so each pair-returning warm call now takes its own bind.

### ⚠ BREAKING — Result-taking functions take both halves

A `Result` passed as a *parameter* is two registers now:

```
- fn sk_result_code(r)              + fn sk_result_code(r_tag, r)
```

21 in-repo callers updated; **zero external consumers**, so nothing downstream moves. Three test
helpers changed the same way — `err_or_finite`, `roots_all_finite`, `khroots_all_finite`.

### Fixed — `char_value` collided with varna

sankhya's `char_value(ch)` (Roman numeral → value) and varna's
`char_value(script_code, system, ch)` (gematria) are different functions sharing a name. Both were
in scope; before 6.6.2 that was a silent "last definition wins", so calls to whichever lost
mis-bound their arguments. It surfaced when `varna` moved 2.1.0 → 2.4.1, because 6.6.2 makes a
same-name different-arity duplicate a hard error. sankhya's side moved to `roman_char_value` —
2 callers here, none elsewhere in the ecosystem.

### Changed — dependency pins

| dep | from | to |
|---|---|---|
| `varna` | 2.1.0 | **2.4.1** |
| `itihas` | 2.4.0 | **2.5.0** |
| `avatara` | 2.9.0 | **2.14.8** |

### Worked around — `CYRIUS_DCE=1` segfaults the benchmark binary

`CYRIUS_DCE=1 cyrius build tests/sankhya.bcyr` produces a binary that segfaults immediately
(`rc=139`, zero output). The identical source built without DCE runs clean; DCE removes ~74 % of
that binary. sankhya's **main** binary is built with `CYRIUS_DCE=1` and is unaffected — this is
specific to the bench translation unit.

This is a **cyrius defect, not a sankhya one**, filed upstream as
`docs/development/issues/sankhya-dce-bench-segfault.md`.

**Workaround applied:** the CI Benchmarks step drops `CYRIUS_DCE=1` and builds the bench plainly.
The step is green again and the benchmark numbers are unaffected — DCE is a size optimisation, not
a timing one. The flag is to be **restored** once the upstream fix lands; the workaround carries an
inline comment saying so, and cyrius's roadmap backlog carries the matching follow-up.

⚠ Ruled out during diagnosis, recorded so it is not re-chased: the `itihas` 2.4.0 → 2.5.0 bump
introduced a genuine new `xalloc` duplicate against `avatara`'s (same arity, "last definition
wins"). Pinning `itihas` back removes the warning entirely and the DCE build **still** segfaults,
so the collision is not the cause.

## [3.0.0] — 2026-07-21

Full language port — the entire crate is rewritten from Rust v2.0.0 to Cyrius
(toolchain 6.4.69). 9,857 lines of Rust across 17 files → 10,733 lines of
Cyrius across 37 `src/*.cyr` files. The original Rust source is preserved
verbatim in `rust-old/` for reference. All 15 domain modules retain their full
mathematical and calendrical behavior; `cyrius tests tests/tcyr` reports
**32 passed, 0 failed** (~1,346 assertions).

### Added

- **Cyrius toolchain** — `cyrius.cyml` manifest pinned to Cyrius `6.4.69`, with `VERSION` (`3.0.0`) as the single source of truth, derived into the manifest via `${file:VERSION}`. `math` + `ganita` (folded stdlib) supply the f64/extended-math primitives the Rust build got from `std`/`libm`
- **dist/sankhya.cyr** — single-file distribution bundle generated by `cyrius distlib`, letting consumers (hisab, …) depend on sankhya without vendoring its source tree
- **serial layer** — hand-written, round-trip JSON serialization across a per-module `serial_*.cyr` set. Cyrius has no serde derive, so every public type gets an explicit `<type>_to_json()` / `<type>_from_json()` pair supporting both serialize **and** deserialize. 260 round-trip assertions verify parity
- **tests/sankhya.bcyr** — 18-benchmark suite (`cyrius bench tests/sankhya.bcyr`): all 16 Rust criterion benchmarks ported plus new `coptic` and `aztec` benchmarks
- **adversarial never-panic suite** — 159 assertions of hostile / malformed input across all modules, verifying every public function returns a `Result` error (`sk_fail`) rather than panicking or aborting
- **32 `.tcyr` test suites** under `tests/tcyr/` (plus `tests/foundation.tcyr`), ~1,346 assertions total: 729 per-module, 260 serial round-trip, 198 integration, 159 adversarial/never-panic, 22 foundation. Run with `cyrius tests tests/tcyr`
- **src/lib.cyr** — library aggregator (public API surface) driving the `[lib]` distlib module list; **src/main.cyr** — lean CLI smoke test

### Changed

- **All 15 modules ported to Cyrius idioms** — `mayan`, `babylonian`, `egyptian`, `vedic`, `chinese`, `greek`, `roman`, `islamic`, `gregorian`, `coptic`, `persian`, `hebrew`, `aztec`, `astro`, `epoch` rewritten around i64 arithmetic, offset-enum heap records with accessor functions, `Result` via `Ok` / `sk_fail`, `rem_euclid` / `div_euclid` for calendar modulo, f64 via `f64_from` / `f64_parse`, and the real `#must_use` attribute (Cyrius bare `#attr`, not Rust's no-op `#[attr]`). Foundation modules (`error`, `util`, `f64_util`, `logging`) underpin all of them
- **serde → bayan** — JSON serialization/deserialization now runs through `bayan` (folded stdlib), replacing `serde` / `serde_json`. Full round-trip is retained via the hand-written serial layer
- **tracing → sakshi** — structured logging now runs through `sakshi` (folded stdlib), replacing `tracing`
- **thiserror → code+message error record** — `SankhyaError` is now a `code` + `message` record raised via `sk_fail`, replacing the `thiserror` derive; all fallible functions still return `Result<T>`
- **varna / itihas / avatara now always-on deps** — these git-tagged sibling dependencies (`varna 2.1.0`, `itihas 2.4.0`, `avatara 2.9.0`) were **optional Cargo features** in the Rust crate. Cyrius has no feature-flag system yet, so they are compiled in unconditionally, at **full functional parity** — nothing that was feature-gated is dropped. `net` + `http` come in transitively to satisfy itihas's bundled hoosh HTTP client. Re-introducing true optional/feature gating is a **backlog** item pending Cyrius support

### Breaking

The crate is no longer consumed as a Rust library. Downstream code must migrate
to the Cyrius distribution bundle and its C-style API.

- **Rust crate → Cyrius dist bundle.** Consumers no longer add a `[dependencies] sankhya` crate; they include the single-file bundle `dist/sankhya.cyr` (produced by `cyrius distlib`) and resolve `bayan` / `sakshi` / `math` / `ganita` (and transitively `net` / `http`) from their own `[deps].stdlib`. The Rust toolchain files (`Cargo.toml`, `deny.toml`, etc.) live under `rust-old/`
- **API is C-style free functions, not methods.** Types are Cyrius heap records read through accessor functions rather than Rust structs with methods; `foo.to_long_count()` becomes a free call such as `long_count_from(foo)`. There are no `Display` / `Ord` / `Serialize` / `Deserialize` trait impls — use the module `*_to_json()` / `*_from_json()` functions for JSON and explicit comparison helpers for ordering
- **Errors are code+message records.** `Result<T, SankhyaError>` is now Cyrius `Result<T>` carrying a `code` + `message` record; match on the integer error `code` rather than on `thiserror` variants
- **Optional features are always-on.** The Rust `varna` / `itihas` / `avatara` feature flags no longer exist — their functionality is always present and cannot be opted out of. Builds that previously compiled without these features get the full feature set (and their transitive `net` / `http` deps)

**Migration guide**

1. Drop the `sankhya` crate dependency; `include "dist/sankhya.cyr"` and declare `bayan`, `sakshi`, `math`, `ganita` under `[deps].stdlib` (with `net` + `http` for the hoosh path).
2. Rewrite method calls as free-function calls and replace field access with the generated accessor functions.
3. Replace `serde` (de)serialization with the per-type `*_to_json()` / `*_from_json()` functions.
4. Replace `SankhyaError` variant matching with checks against the returned error `code`; treat any non-`Ok` result as the failure path.
5. Remove any Cargo `features = [...]` selection for `varna` / `itihas` / `avatara` — those integrations are now unconditional.

## [2.0.0] — 2026-04-01

### Breaking

- **epoch** — `MultiCalendarDate` struct gained 7 new fields: `gregorian`, `coptic`, `persian`, `hebrew`, `chinese_sexagenary`, `aztec_tonalpohualli`, `aztec_xiuhpohualli`. Code destructuring this struct must be updated

### Added

- **gregorian** — Proleptic Gregorian calendar with JDN conversions. March-based computational algorithm (Dershowitz & Reingold) with exact roundtrip across 6000+ years. Leap year rules, year-day computation, Display with CE/BCE
- **coptic** — Coptic (Alexandrian) calendar. 13 months (12×30 + Nasie 5/6), Anno Martyrum epoch (284 CE), leap at year mod 4 == 3
- **persian** — Persian Solar Hijri (Jalaali) calendar. Arithmetic leap year algorithm via jalaali-js breaks array (2820-year grand cycle, 683 leaps). Gregorian bridge for JDN conversion. Nowruz-anchored
- **hebrew** — Hebrew (Jewish) lunisolar calendar. Metonic 19-year cycle, molad (mean new moon) computation in chalakim, all four dehiyyot postponement rules (Lo ADU, Molad Zaken, GaTRaD, BeTUTeKPaT). Six year types (353/354/355/383/384/385). 14-variant month enum with Adar/AdarI/AdarII validation
- **aztec** — Aztec (Mexica) calendar systems. Tonalpohualli (260-day sacred cycle, 13×20 with 20 Nahuatl day signs) and Xiuhpohualli (365-day solar cycle, 18×20 + Nemontemi). Caso correlation. Calendar Round (18,980-day / 52-year cycle)
- **chinese** — Sexagenary (60-year) cycle. 10 Heavenly Stems (Tiangan) with CJK characters + 12 Earthly Branches (Dizhi) with zodiac animals. `sexagenary_from_year()` and `sexagenary_from_jdn()`. Anchored to 4 CE = Jiǎ-Zǐ
- **epoch** — Unified `convert()` API: `CalendarDate` enum wrapping all supported calendar types, `calendar_to_jdn()` dispatch, `convert()` for any-to-any conversion through the JDN pivot. Cross-calendar roundtrip verified
- **epoch** — `MultiCalendarDate` now includes Gregorian, Coptic, Persian, Hebrew, Chinese Sexagenary, Aztec Tonalpohualli, and Aztec Xiuhpohualli fields populated by `correlate()`
- **astro** — Archaeoastronomy module. Coordinate types (`CelestialCoord`, `EclipticCoord`, `HorizontalCoord`) with equatorial↔ecliptic↔horizontal conversions. Obliquity of ecliptic (IAU/Lieske 1977)
- **astro** — Star catalog: 20 archaeologically significant stars (Sirius, Canopus, Vega, Thuban, Polaris, Pleiades, etc.) with J2000.0 RA/Dec/magnitude from Hipparcos
- **astro** — Precession-corrected star positions using simplified IAU model (Lieske 1977). Validated: Thuban near pole at 2800 BCE, Polaris not pole star in antiquity. ~0.1° accuracy over 6000 years
- **astro** — Heliacal rising prediction using arcus visionis model (Schaefer 1987). Sirius rising at Memphis validated ~July-August
- **astro** — Solar position (simplified Meeus ch. 25): ecliptic longitude and declination, ~1° accuracy
- **astro** — Monument alignment analysis: `monument_alignment()` checks solstice/equinox sunrise/sunset and star rising points against a bearing. `solstice_sunrise_azimuth()` validated at Stonehenge (~50° NE). `star_rise_azimuth()` for individual stars

## [1.1.0] — 2026-04-01

### Added

- **avatara** — Optional feature-gated dependency on avatara for Saptarishi archetype profiles. When enabled, `MultiCalendarDate` includes `saptarishi_profiles` with personality data for all seven sages
- **itihas** — Optional feature-gated dependency on itihas for historical context. When enabled, `MultiCalendarDate` includes `eras`, `civilizations`, and `events` fields populated by `correlate()`

### Fixed

- **all modules** — Added `#[must_use]` to all 41 `Result`-returning public functions that were missing it, achieving full compliance with the `#[must_use]` on all pure functions principle

## [1.0.0] — 2026-04-01

### Added

- **mayan** — Vigesimal (base-20) number system, Long Count calendar with GMT correlation (JDN 584,283), Tzolkin sacred 260-day cycle with all 20 day signs, Haab solar 365-day calendar with 19 months, Calendar Round (52-year / 18,980-day cycle), Venus synodic cycle (Dresden Codex model), Calendar Round date search (`find_calendar_round()`, `find_tzolkin()`)
- **babylonian** — Sexagesimal (base-60) number system, Saros eclipse cycle (6,585.32 days), reciprocal tables for regular numbers, Plimpton 322 Pythagorean triples (all 15 rows), Babylonian/Heron's square root method with NaN/Inf validation, lunar calendar (Seleucid Era epoch, 12 months, alternating 30/29 days, JDN conversions), synodic month computation, cuneiform display via varna (feature-gated)
- **egyptian** — Unit fraction decomposition (greedy algorithm with overflow checking), Rhind Papyrus doubling multiplication, Egyptian division with unit fraction remainders, 36 stellar decans with ecliptic longitudes, Sothic cycle (Sopdet/Sirius heliacal rising, calendar drift, Censorinus epoch), hieroglyphic numeral display via varna (feature-gated)
- **vedic** — Vedic Nikhilam multiplication (complement method), Sulba Sutra Pythagorean theorem (Baudhayana, 800 BCE), Baudhayana's sqrt(2) approximation (577/408), Katapayadi letter-to-number encoding with Devanagari output via varna (feature-gated), Meru Prastara (Pingala's triangle, 200 BCE)
- **chinese** — Rod numeral arithmetic, Chinese Remainder Theorem (Sun Tzu's algorithm), Lo Shu magic square (3x3), Siamese method for odd-order magic squares, Unicode counting rod display via varna (feature-gated)
- **greek** — Golden ratio (PHI), Fibonacci ratio convergence, Sieve of Eratosthenes, Euclidean GCD/LCM, Archimedes' pi (polygon exhaustion method), Antikythera mechanism gear ratios (7 astronomical cycles), isopsephy and Greek alphabetic numerals via varna (feature-gated)
- **islamic** — Al-Khwarizmi's six canonical quadratic equation forms with solver, Omar Khayyam's cubic equation classification (5 types) with Newton's method root-finding, geometric completion of the square, Hijri calendar (tabular 30-year cycle, leap year logic, JDN conversions, 12 months with Display)
- **roman** — Roman numeral system: decimal ↔ Roman conversion (1–3999), canonical subtractive notation with round-trip validation, arithmetic (add, subtract, multiply, divide with remainder), `RomanNumeral` type with serde support, `is_valid_roman()` validator
- **epoch** — Cross-civilizational epoch correlation: precession of the equinoxes (25,920-year Great Year, canonical ancient value), 12 precessional ages (Leo anchored to Younger Dryas ~10,800 BCE), Seven Sages traditions for all 6 civilizations, `correlate()` multi-calendar "Rosetta Stone" function, cycle alignment search across Sothic/Saros/Venus/Calendar Round/Metonic/precession, Julian year and BP ↔ JDN conversion utilities
- **error** — `SankhyaError` with `InvalidDate`, `InvalidBase`, `InvalidFraction`, `OverflowError`, `ComputationError` variants (`#[non_exhaustive]`, serde, thiserror)
- **varna** optional feature — gates all script-aware display functions (cuneiform, hieroglyphic, Devanagari, Greek alphabetic, CJK counting rods) via the varna multilingual engine
- Full serde (Serialize + Deserialize) support on all public types
- 275 tests: 155 unit, 64 adversarial (hostile input fuzzing), 55 integration, 1 doc test
- 9 modules covering 7 civilizations + cross-civilizational epoch correlation
- 11 Criterion benchmarks across all modules
- 9 per-module examples + 1 overview example
- 5 Architecture Decision Records (ADRs)
- CI/CD: check, clippy, security audit, cargo-deny, MSRV (1.89), cross-platform tests (Linux/macOS), coverage (85% gate), doc warnings, automated release pipeline

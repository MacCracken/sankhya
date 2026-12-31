# Usage Guide

> **Sankhya** (Sanskrit: enumeration/analysis) — ancient mathematical systems,
> historical calendars, and archaeoastronomy as Cyrius functions.

## Philosophy

Sankhya is a **pure computation library** — no I/O, every function synchronous
and deterministic. You feed it an integer, a day count, a Julian Day Number, or a
`CalendarDate`, and read back the same quantity in another representation. The
only "output" path is the serial layer, which builds a JSON string in memory and
parses it back.

Fallible functions return a `Result`: `Ok(value)` on success, or
`sk_fail(code, msg)` (an `Err` wrapping a `SkErr{code, msg}` record) on failure.
Since cyrius 6.6 a `Result` is a register **pair**, so bind both halves:
`var r_t, r_v = f(x);`. Test with `is_ok(r_t)`, unwrap with `result_unwrap(r_t, r_v)`,
read the code with `sk_result_code(r_t, r_v)` and the message with `sk_err_msg(r_v)`.

> Every sample below is compiled and checked by `tests/tcyr/usage_examples.tcyr`;
> edit the two together.

> **No `cargo run --example`.** The Rust crate shipped ten runnable
> `examples/*.rs` (in git at the `2.0.0` tag). Cyrius has no example runner, so
> each of them is folded into a worked example below: mayan, babylonian, egyptian,
> vedic, chinese, greek, roman, islamic and epoch, with `basic.rs` spread across
> them.

## Quick Start

**In-tree** (developing sankhya itself) — `lib.cyr` pulls every module together
in dependency order:

```cyrius
include "src/lib.cyr"

alloc_init();

# 3600 in base 60
var digits = to_sexagesimal(3600);   # vec: [1, 0, 0]  →  "1;0;0"
```

**As a consumer** (e.g. hisab) — include the single bundled file; stdlib and
sibling deps resolve from your own `[deps]`:

```cyrius
include "dist/sankhya.cyr"

alloc_init();
```

## Worked Examples

### Mayan Long Count

`long_count_from_julian_day` is fallible (JDN must be on/after the Mayan epoch,
JDN 584283), so it returns a `Result`. Tzolkin/Haab/Venus take a **day count from
the epoch** and are infallible.

```cyrius
# Long Count for December 21, 2012 (JDN 2456283)
var r_t, r_v = long_count_from_julian_day(2456283);
if (is_ok(r_t) == 1) {
    var lc = result_unwrap(r_t, r_v);
    var s = longcount_to_str(lc);        # "13.0.0.0.0"
    var bak = lc_baktun(lc);             # 13
    var kin = lc_kin(lc);                # 0
}

# Tzolkin / Haab / Venus for a later date (JDN 2461031)
var days = 2461031 - EPOCH_JDN;          # EPOCH_JDN = 584283
var tzolkin = tzolkin_from_days(days);   # tzolkin_to_str(tzolkin)
var haab = haab_from_days(days);         # haab_to_str(haab)
var phase = venus_phase(days);           # VenusPhase code -> venusphase_name(phase)

# Vigesimal (base-20)
var vig = to_vigesimal(8000);            # vec [1, 0, 0, 0]

# Calendar Round forward search: next 4 Ahau 8 Kumku after day 1
var cr_t, cr_v = find_calendar_round(4, DS_AHAU, 8, HM_KUMKU, 1);   # Ok(18980)
```

### Babylonian square root (Heron's method)

`babylonian_sqrt(n, iterations)` takes an **f64** (build it with `f64_from` or
`f64_parse`) and returns `Result` of an f64. This is the YBC 7289 tablet's
sqrt(2) algorithm.

```cyrius
var r_t, r_v = babylonian_sqrt(f64_from(2), 10);
if (is_ok(r_t) == 1) {
    var sqrt2 = result_unwrap(r_t, r_v);   # f64 ~ 1.414213562373095
}
var sx = to_sexagesimal(3600);           # vec [1, 0, 0]
var triples = generate_plimpton_triples();   # vec of the 15 tablet rows
var next = saros_cycle(f64_from(2451545));   # f64 JDN one Saros (6585.32 days) later
```

### Greek: Sieve of Eratosthenes

`sieve(limit)` returns a vec of the primes up to `limit`. GCD/LCM are plain integer
functions; `archimedes_pi` returns a register pair of bounds.

```cyrius
var primes = sieve(100);                 # vec [2, 3, 5, 7, 11, ... , 97]
var n = vec_len(primes);                 # 25
var g = greek_gcd(48, 18);               # 6
var l = greek_lcm(12, 18);               # 36
# Archimedes' bounds on pi after 5 doublings (a register pair: inner, outer)
var lo, hi = archimedes_pi(5);
var phi = greek_phi();                   # f64 ~ 1.618033988749895
var ratio = fibonacci_ratio(40);         # f64 -> approaches phi
var gears = antikythera_gear_ratios();   # vec of named cycles
```

### Roman numerals

`to_roman_str` / `from_roman` are `Result`-returning (range/format validation).
Arithmetic comes in two forms: `roman_*` on integer values, `romannum_*` on
`RomanNumeral` records built with `romannum_from_value`.

```cyrius
var r_t, r_v = to_roman_str(1776);
var s = result_unwrap(r_t, r_v);         # "MDCCLXXVI"
var v_t, v_v = from_roman(str_from("MCMXCIX"));
var n = result_unwrap(v_t, v_v);         # 1999
# Arithmetic on values: each returns a Result of a RomanNumeral
var sum_t, sum_v = roman_add(1776, 248);         # Ok(MMXXIV)
var q_t, q_v = roman_divide(17, 5);              # Ok(quotient III, remainder II)
# Validation (1/0, never panics)
var good = is_valid_roman(str_from("XIV"));      # 1
var bad = is_valid_roman(str_from("IIII"));      # 0
```

Operands are Rust's `u32`: a negative or larger operand is `Err(InvalidBase)`, and a
sum or product past `u32::MAX` is `Err(Overflow)` with Rust's message.

### Egyptian fractions, multiplication and the Sothic cycle

`decompose` writes a fraction as distinct unit fractions by the greedy method (ADR-001) and
returns `Result` of a vec of denominators. Doubling multiplication and division follow the
Rhind papyrus.

```cyrius
var f_t, f_v = decompose(3, 7);          # Ok(vec [3, 11, 231]): 3/7 = 1/3 + 1/11 + 1/231
var g_t, g_v = decompose(5, 11);         # Ok(vec [3, 9, 99])
var prod = egyptian_multiply(12, 13);    # 156, by doubling
var d_t, d_v = egyptian_divide(10, 3);   # Ok(EgyDiv): egydiv_quotient 3, egydiv_fractions [3]
var sirius = sopdet();                   # Decan record: decan_number 20, "Sopdet"
var drift = sothic_drift(100);           # f64 25.0 days after 100 years
var pos = sothic_position(J2000_JDN);    # SothicPos: cycle 1, year 400, drift 100.0 days
```

### Vedic mathematics

```cyrius
var s2 = sulba_sqrt2();                  # f64 ~ 1.4142156862745 (Baudhayana's 577/408)
var diag = sulba_diagonal(f64_from(3), f64_from(4));   # f64 5.0
var n_t, n_v = vedic_multiply_nikhilam(97, 96);
var steps = result_unwrap(n_t, n_v);     # nk_base 100, nk_da 3, nk_db 4, nk_cross 93
var p = nk_product(steps);               # 9312
var enc = katapayadi_encode(314);        # "gha-ka-ga" (digits written in reverse)
var k_t, k_v = katapayadi_decode(enc);   # Ok(314)
var m_t, m_v = meru_prastara(6);         # Ok(6 rows); the last is [1, 5, 10, 10, 5, 1]
```

### Chinese mathematics

`chinese_remainder` takes a vec of `crt_pair(remainder, modulus)` records and an out
pointer. It returns 1 and writes the smallest non-negative solution. It returns 0 (None)
when the moduli are not pairwise coprime, when their product passes 2^128 − 1 (as Rust's
u128 did), or when the solution passes 2^63 − 1. `magic_square(n)` returns 0 for even n or n < 3.

```cyrius
# Sun Tzu's problem: x = 2 (mod 3), x = 3 (mod 5), x = 2 (mod 7)
var pairs = vec_new();
vec_push(pairs, crt_pair(2, 3));
vec_push(pairs, crt_pair(3, 5));
vec_push(pairs, crt_pair(2, 7));
var x = 0;
var found = chinese_remainder(pairs, &x);   # 1, and x = 23
var a = rod_numeral_new(42);
var b = rod_numeral_new(17);
var sum = rod_value(rod_add(a, b));         # 59; rod_numeral_to_str renders the rods
var lo_shu = magic_square(3);               # rows [2,7,6] [9,5,1] [4,3,8]
var magic = is_magic_square(lo_shu);        # 1 (every line sums to 15)
var sq5 = magic_square(5);                  # Siamese method, magic constant 65
```

### Islamic algebra and the Hijri calendar

The solvers take f64 coefficients and return records: `aljabr_sol_form` is one of
al-Khwarizmi's six forms (`ALJ_*`), and `aljabr_sol_roots` / `khres_roots` are vecs of
f64 roots in ascending order.

```cyrius
var q_t, q_v = solve_al_jabr(f64_from(1), f64_from(10), f64_from(0 - 39));
var sol = result_unwrap(q_t, q_v);       # x^2 + 10x = 39: ALJ_SQUARES_AND_ROOTS_EQUAL_NUMBER
var roots = aljabr_sol_roots(sol);       # [3.0]
var c_t, c_v = complete_the_square(f64_from(10), f64_from(39));
var sq = result_unwrap(c_t, c_v);        # csq_x 3.0, csq_area 64.0
var k_t, k_v = classify_khayyam_cubic(f64_from(1), f64_from(0), f64_from(6), f64_from(0 - 20));
var kh = result_unwrap(k_t, k_v);        # x^3 + 6x = 20: KCT_CUBE_AND_THING_EQUAL_NUMBER, root 2
var epoch = jdn_to_hijri(HIJRI_EPOCH_JDN);              # "1 Muharram 1 AH"
var day = jdn_to_hijri(f64_parse("2460767.5"));         # "3 Shawwal 1446 AH"
var leap = hijri_is_leap(hijri_date_year(day));         # 0
```

### Heliacal rising

`heliacal_rising` finds a catalog star's first appearance at dawn after a start JD, for an
observer's latitude and longitude. It uses the classical arcus visionis test: the star on the
true horizon while the Sun is far enough below it. That puts Sirius within a day of the dated
Egyptian risings (ADR-013). `next_sopdet_rising` is the same search for Sirius on the Memphis
meridian.

```cyrius
# Sirius at Memphis in 239 BCE (Julian), searching from noon on 1 June
var h_t, h_v = heliacal_rising(SN_SIRIUS, f64_parse("1634280.0"), f64_parse("29.85"), f64_parse("31.25"));
var rising = he_jdn(result_unwrap(h_t, h_v));   # JD 1634328.0: 19 July, as the Canopus decree records
var av = arcus_visionis(f64_from(1));            # 11.5 degrees for a first-magnitude star (Schoch)
var s_t, s_v = next_sopdet_rising(f64_from(2451545), f64_from(30));   # Ok(JD 2451761.0): 4 August 2000
```

### Cross-calendar `convert()`

The `epoch` capstone bridges every system. Wrap a source date in a
`CalendarDate` variant (`caldate_gregorian`, etc.), then `convert()` routes it
through a Julian Day Number and correlates it across all calendars into a
`MultiCalendarDate`. Read fields with the `mcd_*` accessors.

```cyrius
# Gregorian 2012-12-21 -> all systems (months are 0-based enum codes: GM_DECEMBER)
var greg = gregorian_date_new(2012, GM_DECEMBER, 21);
var r_t, r_v = convert(caldate_gregorian(greg));
if (is_ok(r_t) == 1) {
    var mcd = result_unwrap(r_t, r_v);
    var jdn = mcd_jdn(mcd);              # f64 Julian Day Number (2456282.5)
    var lc = mcd_mayan_lc(mcd);          # Long Count record (0 before the epoch)
    var age = mcd_age(mcd);              # precessional AgePosition record
}
# Direct JDN correlation (no CalendarDate wrapper); no init call is needed
var c_t, c_v = correlate(J2000_JDN);
var bp = bp_to_jdn(f64_from(12800));     # 12,800 years Before Present -> JDN
var pos = precessional_age(J2000_JDN);   # AgePosition record
var sages = seven_sages();               # vec of the six Seven Sages traditions
var saros = cycle_period(CN_SAROS);      # f64 ~ 6585.32 days
var metonic = cycle_period(CN_METONIC);  # f64 6939.75 days (19 Julian years)
```

Every function builds the tables and constants it needs on first use (from 3.1.3), so
`*_init()` calls are optional before calling one. The f64 constants held in globals are not:
`GREGORIAN_EPOCH_JDN`, `PERSIAN_EPOCH_JDN`, `HEBREW_EPOCH_JDN`, `SAROS_DAYS`, the epoch
module's Great Year and Before Present constants and the like read 0 until their module has
initialised. Before reading one directly, call that module's `*_init()` or any of its
functions, or use an accessor such as `gregorian_epoch_jdn()`. A month outside its calendar's range, a day below 1, an unknown variant,
or a non-finite or |JDN| > 1e14 input is an `Err(InvalidDate)`, never a crash or a
garbage `Ok`.

### JSON round-trip (serial layer)

Every domain type has `<type>_to_json(p)` → `Str`, `<type>_from_json(v)` → a `Result`
(from 3.2.0), and `<type>_eq(a, b)` for verification. Parse a JSON string into a `bayan`
value with `sk_json_parse` before calling `_from_json`.

```cyrius
var r_t, r_v = long_count_from_julian_day(2456283);
var lc = result_unwrap(r_t, r_v);
var js = longcount_to_json(lc);          # {"baktun":13,"katun":0,"tun":0,"uinal":0,"kin":0}
var b_t, b_v = longcount_from_json(sk_json_parse(js));   # Ok(LongCount) or Err
var same = longcount_eq(lc, result_unwrap(b_t, b_v));   # 1
# Malformed input is an Err with serde's message.
var e_t, e_v = longcount_from_json(sk_json_parse(str_from("{\"baktun\":13}")));
var msg = sk_err_msg(e_v);               # "missing field `katun`"
```

Decoding follows serde's derive for the Rust type (ADR-009). A struct must be a JSON object
with every non-`Option` field present; unknown keys are ignored. An integer must fit the Rust
field type (`u8`, `u32`, …) and a float is not an integer; a `u64` (`nikhilam_from_json`,
`meru_from_json`) goes up to 2^63 − 1, because a value here is an i64. An `Option` is `None`
when missing or `null`. An enum is its variant name. The error code is `SKE_DESERIALIZE`, and the
message is serde's: `missing field \`x\``, `unknown variant \`Foo\`, expected one of …`,
`invalid type: floating point \`1.5\`, expected u8`, `invalid value: integer \`-5\`,
expected u8`. As with serde, a decoder checks types, not calendar rules: a day of 40 decodes,
and `gregorian_to_jdn` rejects it.

> From 3.3.0 a `MultiCalendarDate` round-trips in full, its itihas eras, civilizations
> and events and its avatara Saptarishi profiles included: they decode through itihas's
> and avatara's own decoders, and an error inside them carries that library's message.
> Each Saptarishi entry is serde's `[name, profile]` tuple with the whole profile
> ([ADR-010](../adr/010-context-decoding-through-upstream-codecs.md)).

### Errors

Every `Err` carries a `SkErr` record: read its code with `sk_err_code` and its message with
`sk_err_msg`. From 3.3.2, `sk_err_to_str` renders it for people, and `serial_error.cyr` writes
and reads it as JSON in the serial layer's tagged form.

```cyrius
var d_t, d_v = gregorian_to_jdn(gregorian_date_new(2024, GM_JANUARY, 0));
var text = sk_err_to_str(d_v);           # "invalid date: day 0 out of range for January 2024 (max 31)"
var ej = sk_err_to_json(d_v);            # {"InvalidDate":"day 0 out of range for January 2024 (max 31)"}
var back_t, back_v = sk_err_from_json(sk_json_parse(ej));   # Ok(SkErr)
var same_err = sk_err_eq(d_v, result_unwrap(back_t, back_v));   # 1
```

## Conventions

- **Years** use astronomical numbering — negative = BCE (`(0 - 2499)` for 2500 BCE),
  positive = CE. Epoch constants: `EPOCH_JDN` (Mayan, 584283), `J2000_JDN`,
  `YOUNGER_DRYAS_JDN`.
- **Floats** are opaque f64 handles — build with `f64_from(int)` / `f64_parse("…")`,
  operate with `f64_add/sub/mul/div/sqrt`, never native float literals.
- **Errors** never panic. Fallible calls return a `Result` pair; check `is_ok(r_t)`
  before `result_unwrap(r_t, r_v)`. The adversarial suite enforces this.
- **Logging** is off unless initialized, as the Rust crate's was: call
  `sankhya_log_init()` (or `sankhya_log_init_level(level)`) to see sankhya's sakshi
  traces. Until then no log site prints or formats anything.

## Testing & Benchmarks

```sh
cyrius test tests/tcyr        # 38 suites -> "38 passed, 0 failed"
cyrius bench tests/sankhya.bcyr # 24 benchmarks
```

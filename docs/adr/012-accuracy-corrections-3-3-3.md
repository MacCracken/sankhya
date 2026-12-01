# 012 — Accuracy corrections in 3.3.3: two epochs, the Sun, and rod numerals

**Status**: Accepted (v3.3.3)
**Date**: 2026-12-01

## Context

Accuracy against primary sources is the correctness bar (CLAUDE.md, ADR-011 as amended). The
Rust 2.0.0 crate set only the port's functional scope. ADR-008 corrected the first set of
values the port had carried over from it. The audit that retired `rust-old/` left four
accuracy items on the roadmap, and 3.3.3 takes them: #21, #22, #10 and #11. Each was checked
against a source that does not reuse the questioned value.

## Decision

### Babylonian epoch: 1 Nisannu SE 1 is 3 April 311 BCE (#21)

`BABYLONIAN_EPOCH_JDN` was 1607738.5, with a comment saying "1 Nisannu, Year 1 SE (April 3,
311 BCE Julian)". The value is the midnight that starts 1 October 312 BCE. That is the
autumn epoch of the Macedonian reckoning of the Seleucid Era, not the spring one.

The module's months start at Nisannu (`BM_NISANNU` = 0), so its year 1 must begin on
1 Nisannu SE 1. In the Babylonian reckoning that is 3 April 311 BCE, Julian (Parker &
Dubberstein, *Babylonian Chronology 626 B.C.–A.D. 75*, 1956). A Julian-calendar day-number
computation gives JDN 1607923 at noon. The constant is now 1607922.5, the midnight that
starts that day, the module's usual convention.

Every Babylonian date moves 184 days later. `babylonian_to_jdn(SE 1, Nisannu, 1)` used to
land in October.

### Younger Dryas anchor: 12,800 cal BP, counted from 1950 (#22)

`YOUNGER_DRYAS_BP` was 12,800, but `YOUNGER_DRYAS_JDN` was J2000.0 minus 12,800 Julian years.
That counts from 2000, so the two constants named instants 50 years apart, and
`jdn_to_bp(YOUNGER_DRYAS_JDN)` was 12,850.

- BP counts from 1950 (Stuiver & Polach 1977), and the module cites that convention.
- The Younger Dryas boundary is dated 12,835–12,735 cal BP on four continents (Kennett et
  al., PNAS 112(32), 2015), which brackets 12,800 cal BP.
- `YOUNGER_DRYAS_JDN` is now `bp_to_jdn(12800)` = −2241917.5, about 10,850 BCE.

The precessional-age model starts the Age of Leo at this instant, so every age boundary
moves 50 years earlier: Pisces now runs from about 50 BCE to 2110 CE, and Aquarius from
2110 CE. The vernal-point longitude moves by 50/72 = 0.69°.

ADR-003's 25,920-year Great Year and the 1°/72-year rate are unchanged. They describe what
the model encodes, not the astronomical precession rate.

### The Sun: Meeus ch. 25 in full, checked against JPL Horizons (#10)

`solar_longitude` used the mean longitude and a two-term equation of centre with no T terms,
and returned the true longitude. It now uses Meeus's low-accuracy method in full:

- the T² term of the mean longitude L0 (25.2);
- the T² term of the mean anomaly M (25.3);
- the three-term equation of centre with its T terms (Meeus p. 164);
- aberration and nutation in longitude (25.8), so the result is the apparent longitude an
  observer sees.

`solar_declination` uses that apparent longitude, with the mean obliquity corrected by
0.00256 cos Ω (25.8).

JPL Horizons (DE441 ephemeris; apparent, geocentric, ecliptic and equator of date, TT) was
the independent check, at 60 instants from 3001 BCE to 3001 CE. The table gives the largest
error in each span:

| Span | Longitude, before | Longitude, after | Declination, before | Declination, after |
|------|------|-----|------|-----|
| 1000 BCE – 3000 CE | 0.38° | 0.007° | 0.15° | 0.003° |
| 3000 BCE – 3000 CE | 0.86° | 0.046° | 0.32° | 0.013° |

The new code reproduces Meeus Example 25.a (λ 199.90894°, δ −7.78507°). For that date
Horizons agrees with Meeus's VSOP87 result (Example 25.b) to 0.00004°.

### Rod numerals alternate by place value (#11)

`to_unicode_rods` wrote every digit with the vertical rods. The rule the Sunzi Suanjing
gives, 一縱十橫，百立千僵, makes units vertical, tens horizontal, hundreds vertical,
thousands horizontal, and so on. Unicode encodes the two forms as COUNTING ROD UNIT DIGIT
ONE–NINE (vertical, U+1D360–1D368) and COUNTING ROD TENS DIGIT ONE–NINE (horizontal,
U+1D369–1D371). Even places now take the vertical form, from varna, and odd places the
horizontal form, a nine-glyph table in sankhya because varna has only the vertical set. 42
is 𝍬𝍡, not 𝍣𝍡. An empty place is still a space.

## Consequences

- **Positive:** each of these values agrees with its source. The two Younger Dryas
  constants name one instant, and the Sun is good to about 0.01° over the historical span
  sankhya covers.
- **Negative: output changes**, so a consumer that stored any of these values must
  re-baseline. The CHANGELOG lists each:
  - every Babylonian date (+184 days);
  - every precessional age position and boundary (−50 years);
  - every solar longitude and declination, so heliacal-rising dates can move by a day;
  - every rod rendering with two or more digits.
- **Neutral:** two items stay open:
  - The heliacal model itself is unchanged; it is the roadmap's 3.4.x line.
  - The horizontal rod glyphs could move to varna if it adds them, which would be a varna
    release.

## Alternatives considered

- **Keep 1607738.5 and correct the comment to say 1 October 312 BCE.** Rejected. The
  calendar starts its years at Nisannu, a spring month, so an autumn epoch makes "1
  Nisannu" fall in October.
- **Keep the Younger Dryas JDN and set `YOUNGER_DRYAS_BP` to 12,850.** Rejected. 12,800 BP
  is the value the module, its sources and its docs state. The JDN was the one computed with
  the wrong zero.
- **A higher-accuracy solar theory (VSOP87 or an ephemeris).** Not needed: the full ch. 25
  method is within 0.01° from 1000 BCE on, well below what the calendar and alignment
  functions resolve.

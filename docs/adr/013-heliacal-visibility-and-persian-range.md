# 013 — Classical heliacal visibility, star proper motion, and the Persian calendar's range

**Status**: Accepted (v3.4.0)
**Date**: 2026-12-01

## Context

Accuracy is the correctness bar (CLAUDE.md, ADR-011 as amended). Two accuracy questions
sankhya could answer on its own made up the 3.4.x line.

**Heliacal rising.** `heliacal_rising` called a star visible when its ecliptic-longitude
elongation from the Sun lay between the arcus visionis and 20° more, on the west side. The
arcus visionis was 11 + 1.7 × magnitude, 8.5° for Sirius. But an arcus visionis is the
Sun's depression below the horizon at the moment the star rises. Longitude elongation
ignores the observer's latitude and the star's ecliptic latitude, which for Sirius is about
−40°. Against the record, Sirius came out about a month early in antiquity and 19 days
early today. `egyptian::next_sopdet_rising` used a separate rule, 1 January + 200 days +
1 day per degree from 30° N, with no precession. By 2000 CE that rule was two weeks early.

**Persian range.** The Jalaali break table (jalaali-js) defines the calendar for −61..3177
AP only. Outside that range, `persian_to_jdn` returned JDNs extrapolated from the 33-year
rule, which are not the calendar.

## Decision

### The classical heliacal criterion

A star rises heliacally on the first morning when, at the moment it reaches the true
horizon (geometric altitude 0, no refraction), the Sun is at least the arcus visionis below
the horizon and east of the meridian. On the morning before, that does not hold. Each day is
judged at 04:48 local mean time on its local date, so the observer's longitude, which the
old search ignored, now sets that instant.

- **Arcus visionis by magnitude:** Schoch's table for first morning visibility (MNRAS 84,
  731–734, 1924), interpolated: 9.5° at magnitude −1, 10.5° at 0, 11.5° at 1, 13.5° at 2
  and 16° at 3, extended past the ends with the end slopes.
- **Sirius:** 9.75°. Schaefer (JHA 31, 2000) and Gautschy ("The star Sirius in ancient
  Egypt and Babylonia") derive a mean of 10° from dated Egyptian risings. They measure with
  the star at an apparent altitude of 2–3°, so less 0.2–0.3° of refraction gives the
  classical 9.7–9.8°.

### Star proper motion

Sirius has moved about 0.8° since antiquity, and Arcturus 1.4°, which is enough to move a
heliacal rising by a day. With proper motion the Canopus-decree check below comes out
exact; without it, it is a day late.

- The catalog now carries the Hipparcos new-reduction proper motions (van Leeuwen 2007,
  VizieR I/311) for its 20 entries. The Pleiades entry takes Alcyone's.
- `star_position_at` moves the J2000 position on the sphere to the date (unit vector plus
  tangential velocity, renormalised) and then precesses it.
- `star_pm_ra` and `star_pm_dec` expose the motions.
- `star_j2000` is unchanged.

### One heliacal model

`next_sopdet_rising` now returns `heliacal_rising` for Sirius on the Memphis meridian. Its
latitude check (−60..60) is unchanged.

### Checked against the record

All dates are Julian, except Cairo, which is Gregorian:

| Record | Place | Recorded | Model |
|--------|-------|----------|-------|
| Canopus decree | Memphis, 29.85° N | 19 July 239 BCE | 19 July (0) |
| Censorinus | Memphis | 21 July 139 CE (Gautschy) | 20 July (−1) |
| Ptolemy, *Phaseis* | 31° N, 2nd c. CE | 22 July | 21 July (−1) |
| Today (Sky & Telescope) | Cairo, 30.04° N | 3 August | 4 August (+1) |

The old proxy gave 19 June, 21 June, 21 June and 15 July.

### The Persian range

`persian_to_jdn` returns `Err(InvalidDate)` for a year outside −61..3177 AP, as jalaali-js
does. The functions with no error path cannot refuse, so they keep extrapolating, and their
docs now say the result is not the calendar there:

- `jdn_to_persian`, which `correlate` calls for every JDN;
- `persian_is_leap`;
- `persian_year_days`.

The new `persian_year_in_range(year)` says which case applies.

## Consequences

- **Positive:** heliacal risings match the dated record to a day, star positions in
  antiquity include proper motion, and a Persian date the calendar does not define is
  refused rather than invented.
- **Negative: output changes.**
  - Every `heliacal_rising` and `next_sopdet_rising` result moves, by weeks.
  - `star_position_at` and `star_rise_azimuth` move for any date other than J2000, by up to
    a degree for fast-moving stars over millennia.
  - `persian_to_jdn` refuses years it used to answer.
  - `arcus_visionis(m)` returns Schoch's values instead of 11 + 1.7m.
  - `heliacal_rising_sirius` changes cost.
- **Neutral:**
  - The visibility test is the classical one, not a photometric model with extinction
    (Schaefer 1987). Within a day of the record it is enough, and a photometric model would
    need per-site atmospheric data sankhya does not have.
  - ΔT is not applied, so in antiquity the evaluation instant is hours off in TT. That moves
    the Sun by less than 0.3°, which is within the one-day margin.
  - `egyptian.cyr` now depends on `astro.cyr`, which moved ahead of it in the module order.

## Alternatives considered

- **Recalibrate the elongation proxy.** Rejected. It cannot see latitude, so no single
  constant fits Memphis and Cairo across 2,000 years.
- **Schoch's table for Sirius too (about 9.0–9.3°).** Rejected. Those values are for
  Babylon's clear sky, and the Egyptian record needs about 9.75° classical.
- **Reject Persian JDNs outside the range in `jdn_to_persian`.** Not possible without
  changing a total function's API. `MultiCalendarDate` needs a Persian date for every JDN.

# Airspace description format (pseudo-AIP)

A strict, line-based subset of AIP wording. One file describes aerodromes,
significant points and airspace volumes.

## General rules

- One statement per line: keyword, then value. Keywords are upper case.
- `#` starts a comment that runs to the end of the line. Blank lines are
  ignored.
- A line has at most 200 characters, comment included. A file has at most
  10 000 lines.
- Any number of spaces may come before the keyword and after the value.
  Keyword and value are separated by one or more spaces.
- Tabs are not allowed anywhere.
- Lines may end as on Linux (LF) or as on Windows (CR LF).
- Each block starts with `AERODROME`, `POINT` or `AIRSPACE` followed by a
  name, and ends with `END`.
- Statements inside a block appear in the fixed order shown below. Every
  statement is mandatory.
- Any error (unknown keyword, wrong order, invalid value, missing statement)
  stops reading and reports the line number. Nothing is skipped silently.
- Names are identifiers: 1 to 24 characters, only upper-case letters `A`
  to `Z`, digits and `-`, e.g. `CTA-W-UPPER`. The ANSP of a volume is
  written the same way.
- Names are unique within the file.

## Coordinates

Degrees, minutes and seconds, as in AIP:

```
DDMMSSN DDDMMSSE
```

- Latitude: 2 digits of degrees, then `N` or `S`.
- Longitude: 3 digits of degrees, then `E` or `W`.
- Example: `600000N 0164000E` is 60°00'00" N, 16°40'00" E.

## Blocks

### Aerodrome

As the aerodrome reference point (ARP) in AIP AD 2.

```
AERODROME APTW
  POSITION  600000N 0170000E
END
```

### Significant point

As significant points in AIP ENR 4.4.

```
POINT ORVAL
  POSITION  600000N 0180000E
END
```

### Airspace

```
AIRSPACE <name>
  TYPE      CTR | TMA | CTA
  CLASS     A | B | C | D | E | F | G
  ANSP      <name>
  UNIT      TWR | APP | ACC
  LATERAL   <lateral limits>
  UPPER     <vertical limit>
  LOWER     <vertical limit>
END
```

Lateral limits, one of:
- Circle: `CIRCLE RADIUS <n> NM CENTRED ON <coordinates>`
- Polygon: three or more coordinates separated by ` - `, on one line,
  without repeating the first point at the end.

Vertical limits, one of:
- `SFC` — surface
- `<n> FT AMSL` — feet above mean sea level
- `FL <n>` — flight level
- `UNL` — unlimited

`<n>` is a whole number. Leading zeros are allowed, as in AIP:
`FL 095` is the same as `FL 95`.

Upper limit comes before lower limit, as in AIP tables. The vertical range is
half-open: [lower, upper). The lower limit must be below the upper limit.

### Consistency between volumes

- Airspace volumes never overlap: no point belongs to two volumes.
- Space not covered by any volume is uncontrolled, class G.
- Volumes that touch share exactly the same boundary coordinates.

## Example

```
AIRSPACE CTR-W
  TYPE      CTR
  CLASS     D
  ANSP      ANSP-WEST
  UNIT      TWR
  LATERAL   CIRCLE RADIUS 10 NM CENTRED ON 600000N 0170000E
  UPPER     2500 FT AMSL
  LOWER     SFC
END

AIRSPACE CTA-W-LOWER
  TYPE      CTA
  CLASS     C
  ANSP      ANSP-WEST
  UNIT      ACC
  LATERAL   623000N 0150000E - 623000N 0250000E - 573000N 0250000E - 573000N 0150000E
  UPPER     FL 245
  LOWER     FL 95
END
```

## Interpretation in the model

Under the model simplifications in `docs/conventions.md`:

| Value | Feet |
|---|---|
| `SFC` | 0 |
| `<n> FT AMSL` | n |
| `FL <n>` | n × 100 |
| `UNL` | 66 000 |

- Polygon edges are straight lines in latitude and longitude, not great
  circles.
- An FIR is not described by a block of its own. Its lateral boundary is the
  boundary of its CTAs.

## Not supported

Arcs, limits defined "along" another boundary, frequencies and hours of
operation. Real AIP data uses them; this format does not.

## Limits and unchecked rules

`POINT` blocks are defined by the format but not read yet: a file that
contains one is rejected.

Limits of values; anything beyond them is an error:
- A file has at most 10 aerodromes and at most 100 airspace volumes. These
  are only limits: the data read from a file holds exactly as many
  aerodromes and volumes as the file defines.
- A polygon has 3 to 20 corners.
- A circle's radius is a whole number of NM, from 1 to 500.

The last corner of a polygon must not repeat the first. Two corners are the
same point if their texts are equal, and also in these cases, where
different texts denote the same point:
- the equator: `000000N` and `000000S`;
- the prime meridian: `0000000E` and `0000000W`;
- the 180° meridian: `1800000E` and `1800000W`;
- a pole: `900000N` or `900000S` with any longitude.

Not checked by the reader. A file that breaks these rules is accepted, and
the rule is the author's responsibility:
- polygons whose edges cross each other;
- the order of the corners of a polygon;
- overlaps between airspace volumes.

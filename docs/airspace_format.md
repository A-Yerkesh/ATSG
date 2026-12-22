# Airspace description format (pseudo-AIP)

A strict, line-based subset of AIP wording. One file describes aerodromes,
significant points and airspace volumes.

## General rules

- One statement per line: keyword, then value. Keywords are upper case.
- `#` starts a comment that runs to the end of the line. Blank lines are
  ignored.
- Each block starts with `AERODROME`, `POINT` or `AIRSPACE` followed by a
  name, and ends with `END`.
- Statements inside a block appear in the fixed order shown below. Every
  statement is mandatory.
- Any error (unknown keyword, wrong order, invalid value, missing statement)
  stops reading and reports the line number. Nothing is skipped silently.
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

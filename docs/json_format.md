# Aeronautical data JSON format

The aerodromes, airspace volumes and significant points of the airspace
description, written by `aip_to_json` for the air situation display. One
JSON document, not a JSON Lines stream: it is static configuration, read
once at start.

## Document

```json
{
  "aerodromes": [ <aerodrome>, ... ],
  "airspace_volumes": [ <airspace volume>, ... ],
  "significant_points": [ <significant point>, ... ]
}
```

All three arrays are always present, empty if the description has none. The
objects in each array are in the order of the description.

## Aerodrome

| Field | Type | Meaning |
|---|---|---|
| `name` | string | identifier, e.g. `"APTW"` |
| `latitude_deg` | number | latitude of the reference position, north positive |
| `longitude_deg` | number | longitude of the reference position, east positive |

## Airspace volume

| Field | Type | Meaning |
|---|---|---|
| `name` | string | identifier, e.g. `"CTR-W"` |
| `type` | string | `"CTR"`, `"TMA"` or `"CTA"` |
| `class` | string | `"A"` to `"G"` |
| `ansp` | string | identifier of the ANSP, e.g. `"ANSP-WEST"` |
| `unit` | string | `"TWR"`, `"APP"` or `"ACC"` |
| `circle` or `polygon` | object or array | lateral limit, see below; exactly one of them |
| `upper_flight_level` | number | upper limit as a flight level |
| `upper_text` | string | upper limit as written in AIP, e.g. `"FL 245"` |
| `lower_flight_level` | number | lower limit as a flight level |
| `lower_text` | string | lower limit as written in AIP, e.g. `"SFC"` |

Lateral limit:
- `circle`: `{"centre": <position>, "radius_nm": <number>}`
- `polygon`: `[<position>, ...]`, 3 to 20 corners in the order of the
  description, the first corner not repeated at the end.

A position is `{"latitude_deg": <number>, "longitude_deg": <number>}`.

The texts of the limits are written in one form: `SFC`, `<n> FT AMSL`,
`FL <n>` without leading zeros, and `UNL`.

## Significant point

| Field | Type | Meaning |
|---|---|---|
| `name` | string | identifier, e.g. `"CORDA"` |
| `latitude_deg` | number | latitude of the point, north positive |
| `longitude_deg` | number | longitude of the point, east positive |

## Numbers

- Degrees have 6 decimals: 10⁻⁶ degrees is about 0.1 m.
- Flight levels have 2 decimals, e.g. `245.00`.
- The radius is a whole number of NM.

## Layout

Each aerodrome, airspace volume and significant point is on its own line,
indented by four spaces inside its array, so that the file can be read and
compared line by line.

## Writing

The file is first written in full under its name with `.tmp` added, then
the old file is deleted and the new one renamed. A reader may for a moment
find no file, but never a file that is only partly written.

## Example

```json
{
  "aerodromes": [
    {"name": "APTW", "latitude_deg": 60.000000, "longitude_deg": 17.000000}
  ],
  "airspace_volumes": [
    {"name": "CTR-W", "type": "CTR", "class": "D", "ansp": "ANSP-WEST", "unit": "TWR", "circle": {"centre": {"latitude_deg": 60.000000, "longitude_deg": 17.000000}, "radius_nm": 10}, "upper_flight_level": 25.00, "upper_text": "2500 FT AMSL", "lower_flight_level": 0.00, "lower_text": "SFC"}
  ],
  "significant_points": [
    {"name": "CORDA", "latitude_deg": 60.333333, "longitude_deg": 25.000000}
  ]
}
```

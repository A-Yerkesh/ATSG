# ATSG conventions

Conventions shared by all pieces. Changing them later is expensive, so they
change only by explicit decision.

## Principle

Follow real ATM standards and protocols (ICAO, ASTERIX, AIP) wherever this is
not too costly in time. Where the project departs from them, record it here
or in the piece's README.

## Position

- Positions exchanged between pieces are WGS84 latitude and longitude in
  decimal degrees, double precision.
- A piece may use any internal coordinate system. Conversion to and from
  WGS84 happens in one place in that piece.

## Altitude

- Altitude exchanged between pieces is flight level: barometric (pressure)
  altitude referenced to 1013.25 hPa, in hundreds of feet, as a real number
  (for example 352.25), as in ASTERIX.
- Geometric altitude, if needed, is a separate field with its own name.
  It never replaces flight level.

## Time

- Each record carries time of day: seconds since UTC midnight, range
  [0, 86400), significant resolution 1/128 s, as in ASTERIX.
- Time of day is the time of applicability: when the data was true
  (for example, when the aircraft was at that position). Other times, such as
  reception time, are separate fields with their own names.
- The UTC date is carried in the envelope, not in the record.

## Aircraft identification

- Identifiers: callsign and aircraft address (24-bit Mode S address, written
  as six hexadecimal digits, for example `4CA2B6`).
- Both are optional in exchanged data. No piece may assume they are present.
- Two records refer to the same aircraft if at least one identifier present
  in both is equal and no identifier present in both differs.
- If identifiers present in both records differ, it is a conflict: the
  records are not associated and the conflict is reported.

## Exchange format

- Pieces exchange streams of JSON Lines: one envelope per line, ordered by
  time.
- Envelope: metadata about the data (UTC date, source; later, for example,
  reception time).
- Payload: the record itself, with fields that follow ASTERIX where an
  equivalent exists. Later the payload may hold raw ASTERIX bytes; the
  envelope stays the same.
- JSON field names are lower snake case and carry their unit where a value
  has one (for example `latitude_deg`, `time_of_day_s`).

Example:
```json
{"date_utc": "2026-12-19", "source": "SIM", "payload": {"time_of_day_s": 36000.0, "callsign": "FIN123", "aircraft_address": "4CA2B6", "latitude_deg": 60.0, "longitude_deg": 16.6667, "flight_level": 0.0}}
```

## Static configuration

- Airspace is described in the pseudo-AIP format defined in
  `docs/airspace_format.md`. It is the single source of airspace data.

## Model simplifications

All pieces that model the physical world share these simplifications:
- The Earth's surface is flat and at mean sea level: SFC = 0 ft AMSL.
- Atmospheric pressure is always standard: flight level = altitude in feet
  / 100, and feet AMSL equal pressure altitude.
- No terrain.

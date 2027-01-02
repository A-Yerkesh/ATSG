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
- The aircraft address is mandatory in exchanged data, as in ASTERIX CAT021.
  A record without it is invalid.
- The callsign is optional. No piece may assume it is present.
- Two records refer to the same aircraft if their aircraft addresses are
  equal. No other information is used to identify an aircraft.
- Missing optional information, such as the callsign, is not a problem.
- Not implemented yet: optional information that differs from what is
  expected for the aircraft with that address, for example another callsign,
  is a conflict and is flagged. The record still belongs to that aircraft.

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

## ASTERIX

- Aircraft data is exchanged as ASTERIX CAT021 (ADS-B target reports)
  instead of JSON Lines. The edition is a configuration item, and it is
  referred to wherever CAT021 is encoded or decoded.
- Data items used:
  - I021/010: SAC/SIC, the identity of the data source
  - I021/040: target report descriptor
  - I021/071: time of applicability for position
  - I021/080: target address
  - I021/090: quality indicators
  - I021/130: position in WGS84
  - I021/145: flight level
  - I021/170: target identification (callsign)
  - I021/210: MOPS version, the version of the ADS-B equipment
- Other items are not sent.
- CAT021 carries no UTC date, so the date is not exchanged.
- Time, position and flight level follow the conventions above.

## Transport

- ASTERIX data blocks are sent over UDP, one data block per datagram.
- They are sent to one receiver on the same computer (unicast). Multicast,
  one sender to many receivers, may replace it later.
- The address and the port are configuration items. The port is the one
  registered for ASTERIX by IANA.

## Display snapshot

- The display reads a snapshot of the current state, `data/aircraft.json`,
  which is replaced at a fixed interval. The interval is a configuration item.
- This is an exception to the JSON Lines rule: a snapshot is presentation
  output, not an exchange stream.
- The snapshot is written to a temporary file, which is then renamed, so the
  display never reads a half-written file.

## Static configuration

- Airspace is described in the pseudo-AIP format defined in
  `docs/airspace_format.md`. It is the single source of airspace data.
- `aip_to_json` converts it to the JSON format defined in
  `docs/json_format.md`, which the air situation display reads.
- Routes between aerodromes are defined in the library `routes`, by the names
  of their aerodromes and significant points, without coordinates.
  `routes_to_json` writes them in the JSON format defined in
  `docs/route_format.md`, which the air situation display reads.

## Configuration items

- A configuration item is a version or value that several parts of ATSG must
  agree on, for example the edition of an ASTERIX category or the ADS-B
  equipment of the simulated aircraft.
- Configuration items are recorded only in the Ada package
  `Atsg_Configuration`. Code uses its constants and never repeats the values;
  documents refer to it.
- Exception: versions of the compiler and the Ada libraries are recorded only
  in `toolchain/alire.toml`.
- A new edition or version is recorded only together with the code that
  supports it.

## Executables

- A module exits with code 0 on success, as is usual on Linux. It has one
  exit code for a problem with its input, output or command line, and another
  for an internal error, which is a bug. Both are configuration items.
- Problems are reported on standard error, one line each, as
  `<file>:<line>: <message>`, or `<file>: <message>` when no line applies,
  so that editors can jump to the line.
- The main procedure has one last-resort exception handler for `others`.
  It reports an internal error and sets its exit code. This is the only
  place where `others` is handled.

## JavaScript

- Plain JavaScript modules, without dependencies or a build step.
- Names are camel case and carry their unit, e.g. `latitudeDeg`,
  `radiusNm`. Names of constants are upper snake case, e.g.
  `NM_PER_DEGREE`. File names are lower snake case.
- An operation that can fail returns `{ succeeded: true, value }` or
  `{ succeeded: false, error }`, where `error` is a text for people. A
  library routine that reports failure by an exception is called only inside
  a small wrapper that returns such a result.
- Comments follow the same rules as in Ada; the comment on a function is
  directly above it.

## Model simplifications

All pieces that model the physical world share these simplifications:
- The Earth's surface is flat and at mean sea level: SFC = 0 ft AMSL.
- Atmospheric pressure is always standard: flight level = altitude in feet
  / 100, and feet AMSL equal pressure altitude.
- No terrain.

## Naming in Ada

- Every type and subtype name ends in `_Type`, so that it never clashes with
  the name of an object or component.
- Names carry their unit, in both the type and the object.

```ada
subtype Latitude_Deg_Type is Degrees_Type range -90.0 .. 90.0;

Latitude_Deg : Latitude_Deg_Type := 0.0;
```

## Identity and state in Ada records

A record that describes an object that changes over time keeps what
identifies the object apart from what changes. The changing values form a
record of their own, nested in the first one as the component `State`.

```ada
type Aircraft_State_Type is record
   Time_Of_Day_S : Time_Of_Day_S_Type;
   Position      : Aeronautical_Data.Position_Type;
   Flight_Level  : Flight_Level_Type;
end record;

type Aircraft_Type is record
   Address  : Aircraft_Address_Type;
   Callsign : Callsign_Type;
   State    : Aircraft_State_Type;
end record;
```

- The state is replaced as a whole, never one component at a time, so its
  values always belong to the same moment.
- A subprogram that calculates a change returns only the new state, so it
  cannot change the identity.
- Ada does not enforce that the identity stays the same. That is checked in
  review.

## Layout of Ada packages

Declarations in a package spec or body come in this order:
1. named numbers (`Seconds_Per_Minute : constant := 60;`);
2. types, each followed by its subtypes;
3. typed constants;
4. variables;
5. subprogram declarations and expression functions;
6. subprogram bodies.

The order is broken only where the code would not compile otherwise, for
example an expression function that a constant needs, placed directly
above that constant.

Test packages are exempt: each test procedure keeps its declaration
directly above its body. The test report lists which tests exist.

## Package categories in Ada

Each package gets the strongest category it can meet; the compiler checks
it:
- `Pure` if it has no state at all and uses only `Pure` packages;
- otherwise `Preelaborate` if its initial state needs no code to run: no
  package-level values computed by function calls, no start-up statements;
- otherwise no category.

Low-level shared packages are categorised first, because a package can only
have a category if every package it uses has one too.

## Renaming in Ada

- `renames` is fine for objects that cannot change: constants, `in`
  parameters and parts of them, for example a slice of an input text.
- Renaming an object that can change gives one changing object two names.
  It is avoided; where it is needed, it is flagged in review and justified
  in a comment.

## Error handling in Ada

An operation that can fail returns a result record with a Boolean
discriminant. The result holds a value only on success and an error only on
failure, so neither can be read in the wrong case.

```ada
type Position_Error_Type is (Wrong_Length, Not_A_Digit, ...);

type Position_Result_Type (Parsed_Successfully : Boolean) is record
   case Parsed_Successfully is
      when True  => Position : Position_Type;
      when False => Error    : Position_Error_Type;
   end case;
end record;

function Parse_Position (Text : String) return Position_Result_Type;
```

```ada
Reference_Point : constant Position_Result_Type := Parse_Position (Text);

if Reference_Point.Parsed_Successfully then
   --  use Reference_Point.Position
else
   --  report Reference_Point.Error
end if;
```

- The structure is the same everywhere: a Boolean discriminant, one value
  component for success, one component named `Error` for failure.
- The names of the discriminant and the value component depend on the
  context, so that the code reads as plain English:
  `Latitude.Parsed_Successfully`, `File.Read_Successfully`.
- The error is an enumeration of reasons, not a text. Text for people is
  produced where the error is reported.
- A package's error type lists only that package's own reasons. When a call
  to a lower-level package fails, the caller reports one error of its own,
  e.g. `Invalid_Position`, and the lower-level reason is not passed on.
  Lower-level reasons may later be recorded in a log; there is none yet.
- Where several lower-level errors map to errors of the caller, one
  function with a `case` expression does the translation, so the compiler
  checks that every lower-level error is translated:

```ada
function To_Radius_Error
  (Error : Text_Utilities.Whole_Number_Error_Type)
   return Lateral_Limit_Error_Type
is (case Error is
      when Text_Utilities.Not_A_Number     => Radius_Not_A_Number,
      when Text_Utilities.Too_Many_Digits  => Radius_Out_Of_Range,
      when Text_Utilities.Unexpected_Error => Unexpected_Error);
```
- Exceptions are not used to signal failures. Reading the wrong component
  is a programming error, not a normal case.
- A library routine that reports failure by raising an exception, e.g.
  `Ada.Text_IO.Open` for a missing file, is called only inside a small
  wrapper. The wrapper handles the named exceptions of that one call right
  there and returns a result in the usual pattern, so no library exception
  travels further. It never handles `others`: that would also hide
  programming errors.

```ada
function Open_For_Reading
  (File : in out Ada.Text_IO.File_Type; Name : String) return Boolean is
begin
   Ada.Text_IO.Open (File, Ada.Text_IO.In_File, Name);
   return True;
exception
   when Ada.Text_IO.Name_Error | Ada.Text_IO.Use_Error =>
      return False;
end Open_For_Reading;
```
- The discriminant has no default, so no result exists without an explicit
  success or failure.
- A function that chooses between several results has a single `return` of
  one conditional expression. Every path then ends in exactly one result,
  and the compiler rejects a missing `else`.
- Success is the first branch and requires every validity condition to hold.
  All other paths, including the final `else`, are failures. Each condition
  is named once and used both for success and for choosing the error.
- Each specific error has its own `elsif` with its own condition. The final
  `else` gives a general error for cases nobody foresaw; a specific error is
  never chosen by elimination.
- Exception: where it is evident in one place that the branches cover every
  possible case, the last specific error may be the `else`. For example, a
  single condition that is either valid or not. Where seeing that all cases
  are covered needs reasoning or searching the code, the general error stays,
  so the reviewer is certain that unforeseen cases are covered too.

```ada
Minutes_Are_Valid : constant Boolean := Minutes < Minutes_Per_Degree;
Seconds_Are_Valid : constant Boolean := Seconds < Seconds_Per_Minute;
...
return
  (if Minutes_Are_Valid and then Seconds_Are_Valid then
     (Parsed_Successfully => True, Angle_Deg => Angle_Deg)
   elsif not Minutes_Are_Valid then
     (Parsed_Successfully => False, Error => Minutes_Out_Of_Range)
   elsif not Seconds_Are_Valid then
     (Parsed_Successfully => False, Error => Seconds_Out_Of_Range)
   else
     (Parsed_Successfully => False, Error => Unexpected_Error));
```

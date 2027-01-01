# Route JSON format

The predefined routes between aerodromes, written by `routes_to_json` to
`data/routes.json` and read by the air situation display. One JSON document,
not a JSON Lines stream: it is static configuration, read once at start.

## Document

```json
{
  "routes": [ <route>, ... ]
}
```

The array is always present, empty if there are no routes.

## Route

| Field | Type | Meaning | ICAO flight plan |
|---|---|---|---|
| `name` | string | identifier, e.g. `"APTW-APTE"` | none |
| `departure` | string | name of the departure aerodrome | item 13 |
| `points` | array of strings | names of the significant points, in the order they are flown | item 15 |
| `destination` | string | name of the destination aerodrome | item 16 |

All fields are mandatory. `points` may be empty: the route is then a direct
line between the aerodromes.

## Rules

- Names follow the rules for names in `docs/airspace_format.md`.
- A route holds names only. The positions come from the airspace
  description, which stays the single source of coordinates.
- `departure` and `destination` must be aerodromes, and `points` must be
  significant points, of the airspace description.
- Names of routes are unique within the file.
- A point occurs at most once in a route.
- Any error rejects the whole file. Nothing is skipped silently.

## Interpretation in the model

A route is flown in straight lines from the departure aerodrome through each
point in turn to the destination aerodrome. It has no flight levels, speeds
or times.

## Example

```json
{
  "routes": [
    {"name": "APTW-APTE", "departure": "APTW", "points": ["ARNIK", "BELOS", "CORDA", "DUNIR", "ELKOS"], "destination": "APTE"}
  ]
}
```

// Tests of the flat map projection.

import assert from "node:assert/strict";
import { test } from "node:test";

import { nmPerDegreeOfLongitude, toPoint, toPosition } from "./projection.js";

const TOLERANCE = 1e-9;
const REFERENCE_POSITION = { latitudeDeg: 60, longitudeDeg: 25 };

function assertClose(actual, expected) {
  assert.ok(
    Math.abs(actual - expected) < TOLERANCE,
    `${actual} is not close to ${expected}`,
  );
}

test("a degree of longitude is 60 NM at the equator and 30 NM at 60 north", () => {
  assertClose(nmPerDegreeOfLongitude(0), 60);
  assertClose(nmPerDegreeOfLongitude(60), 30);
});

test("the reference position is the origin of the map", () => {
  const point = toPoint(REFERENCE_POSITION, REFERENCE_POSITION);
  assertClose(point.eastNm, 0);
  assertClose(point.northNm, 0);
});

test("a position north-west of the reference is north and west on the map", () => {
  const point = toPoint(
    { latitudeDeg: 62.5, longitudeDeg: 15 },
    REFERENCE_POSITION,
  );
  assertClose(point.eastNm, -300);
  assertClose(point.northNm, 150);
});

test("converting a position to the map and back returns the same position", () => {
  const position = { latitudeDeg: 57.5, longitudeDeg: 33.25 };
  const result = toPosition(
    toPoint(position, REFERENCE_POSITION),
    REFERENCE_POSITION,
  );
  assertClose(result.latitudeDeg, position.latitudeDeg);
  assertClose(result.longitudeDeg, position.longitudeDeg);
});

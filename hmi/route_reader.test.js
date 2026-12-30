// Tests of reading the route JSON.

import assert from "node:assert/strict";
import { test } from "node:test";

import { readRoutes } from "./route_reader.js";

const WEST_AERODROME = { latitudeDeg: 60, longitudeDeg: 17 };
const EAST_AERODROME = { latitudeDeg: 60, longitudeDeg: 33 };
const WEST_POINT = { latitudeDeg: 60.5, longitudeDeg: 19 };
const EAST_POINT = { latitudeDeg: 60.5, longitudeDeg: 31 };

const AIRSPACE = {
  aerodromes: [
    { name: "APTW", position: WEST_AERODROME },
    { name: "APTE", position: EAST_AERODROME },
  ],
  volumes: [],
  significantPoints: [
    { name: "ARNIK", position: WEST_POINT },
    { name: "ELKOS", position: EAST_POINT },
  ],
};

function validRoute() {
  return {
    name: "APTW-APTE",
    departure: "APTW",
    points: ["ARNIK", "ELKOS"],
    destination: "APTE",
  };
}

function assertRejected(document, expectedError) {
  const result = readRoutes(JSON.stringify(document), AIRSPACE);
  assert.equal(result.succeeded, false);
  assert.match(result.error, expectedError);
}

function assertRouteRejected(changes, expectedError) {
  assertRejected({ routes: [{ ...validRoute(), ...changes }] }, expectedError);
}

test("a route is read as positions in the order they are flown", () => {
  const text = JSON.stringify({ routes: [validRoute()] });
  assert.deepEqual(readRoutes(text, AIRSPACE), {
    succeeded: true,
    value: [
      {
        name: "APTW-APTE",
        positions: [WEST_AERODROME, WEST_POINT, EAST_POINT, EAST_AERODROME],
      },
    ],
  });
});

test("a route without points is a direct line", () => {
  const text = JSON.stringify({ routes: [{ ...validRoute(), points: [] }] });
  const result = readRoutes(text, AIRSPACE);
  assert.equal(result.succeeded, true);
  assert.deepEqual(result.value[0].positions, [
    WEST_AERODROME,
    EAST_AERODROME,
  ]);
});

test("a document without routes is valid", () => {
  const result = readRoutes('{"routes": []}', AIRSPACE);
  assert.deepEqual(result, { succeeded: true, value: [] });
});

test("a text that is not JSON is rejected", () => {
  const result = readRoutes("{", AIRSPACE);
  assert.equal(result.succeeded, false);
  assert.match(result.error, /not valid JSON/);
});

test("a document without a list of routes is rejected", () => {
  assertRejected([], /not an object/);
  assertRejected({}, /no list of routes/);
});

test("a route that is not an object is rejected", () => {
  assertRejected({ routes: [null] }, /route number 1: not an object/);
});

test("an invalid route name is rejected", () => {
  assertRouteRejected({ name: "aptw" }, /route number 1: invalid name/);
});

test("a repeated route name is rejected", () => {
  assertRejected(
    { routes: [validRoute(), validRoute()] },
    /name APTW-APTE is not unique/,
  );
});

test("a missing or unknown aerodrome is rejected", () => {
  assertRouteRejected({ departure: undefined }, /invalid departure/);
  assertRouteRejected({ destination: undefined }, /invalid destination/);
  assertRouteRejected(
    { departure: "ARNIK" },
    /unknown departure aerodrome ARNIK/,
  );
  assertRouteRejected(
    { destination: "ARTE" },
    /route APTW-APTE: unknown destination aerodrome ARTE/,
  );
});

test("invalid points are rejected", () => {
  assertRouteRejected({ points: undefined }, /no list of points/);
  assertRouteRejected({ points: ["ARNIK", 5] }, /name of point number 2/);
  assertRouteRejected({ points: ["ELKIS"] }, /unknown point ELKIS/);
  assertRouteRejected({ points: ["APTE"] }, /unknown point APTE/);
  assertRouteRejected(
    { points: ["ARNIK", "ELKOS", "ARNIK"] },
    /point ARNIK is repeated/,
  );
});

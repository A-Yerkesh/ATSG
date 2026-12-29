// Tests of the geometric questions about the airspace.

import assert from "node:assert/strict";
import { test } from "node:test";

import { findCentre, findExtent, findVolumesAt } from "./airspace_query.js";

const REFERENCE_POSITION = { latitudeDeg: 60, longitudeDeg: 25 };

function rectangle(southDeg, northDeg, westDeg, eastDeg) {
  return {
    shape: "polygon",
    corners: [
      { latitudeDeg: northDeg, longitudeDeg: westDeg },
      { latitudeDeg: northDeg, longitudeDeg: eastDeg },
      { latitudeDeg: southDeg, longitudeDeg: eastDeg },
      { latitudeDeg: southDeg, longitudeDeg: westDeg },
    ],
  };
}

const WEST = rectangle(57.5, 62.5, 15, 25);
const EAST = rectangle(57.5, 62.5, 25, 35);

const VOLUMES = [
  {
    name: "ZONE",
    lateralLimit: {
      shape: "circle",
      centre: { latitudeDeg: 60, longitudeDeg: 17 },
      radiusNm: 10,
    },
    upperFlightLevel: 25,
  },
  { name: "WEST-LOWER", lateralLimit: WEST, upperFlightLevel: 245 },
  { name: "WEST-UPPER", lateralLimit: WEST, upperFlightLevel: 660 },
  { name: "EAST-UPPER", lateralLimit: EAST, upperFlightLevel: 660 },
];

function namesAt(latitudeDeg, longitudeDeg) {
  return findVolumesAt(
    { latitudeDeg, longitudeDeg },
    VOLUMES,
    REFERENCE_POSITION,
  ).map((volume) => volume.name);
}

test("volumes at a position are listed from the highest to the lowest", () => {
  assert.deepEqual(namesAt(60, 17), ["WEST-UPPER", "WEST-LOWER", "ZONE"]);
});

test("a circle ends at its radius", () => {
  // 9 NM and 11 NM north of the centre.
  assert.ok(namesAt(60.15, 17).includes("ZONE"));
  assert.ok(!namesAt(60 + 11 / 60, 17).includes("ZONE"));
});

test("a position on a shared boundary belongs to one side only", () => {
  assert.deepEqual(namesAt(60, 25), ["EAST-UPPER"]);
});

test("a position outside all volumes has none", () => {
  assert.deepEqual(namesAt(50, 25), []);
  assert.deepEqual(namesAt(60, 14.9), []);
  assert.deepEqual(namesAt(60, 35.1), []);
});

test("a position in the notch of a concave polygon is outside", () => {
  const concave = {
    name: "CONCAVE",
    lateralLimit: {
      shape: "polygon",
      corners: [
        { latitudeDeg: 58, longitudeDeg: 20 },
        { latitudeDeg: 62, longitudeDeg: 20 },
        { latitudeDeg: 59, longitudeDeg: 25 },
        { latitudeDeg: 62, longitudeDeg: 30 },
        { latitudeDeg: 58, longitudeDeg: 30 },
      ],
    },
    upperFlightLevel: 100,
  };
  const volumesAt = (latitudeDeg, longitudeDeg) =>
    findVolumesAt(
      { latitudeDeg, longitudeDeg },
      [concave],
      REFERENCE_POSITION,
    ).length;
  assert.equal(volumesAt(61, 25), 0);
  assert.equal(volumesAt(58.5, 25), 1);
  assert.equal(volumesAt(61, 20.5), 1);
});

test("the extent covers aerodromes, polygons and whole circles", () => {
  const extent = findExtent({
    aerodromes: [
      { name: "APTN", position: { latitudeDeg: 65, longitudeDeg: 20 } },
    ],
    volumes: [
      {
        lateralLimit: {
          shape: "circle",
          centre: { latitudeDeg: 0, longitudeDeg: 10 },
          radiusNm: 60,
        },
      },
      { lateralLimit: EAST },
    ],
  });
  assert.deepEqual(extent, {
    southWest: { latitudeDeg: -1, longitudeDeg: 9 },
    northEast: { latitudeDeg: 65, longitudeDeg: 35 },
  });
  assert.deepEqual(findCentre(extent), { latitudeDeg: 32, longitudeDeg: 22 });
});

test("an empty airspace has no extent", () => {
  assert.equal(findExtent({ aerodromes: [], volumes: [] }), null);
});

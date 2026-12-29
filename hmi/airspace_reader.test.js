// Tests of reading the aeronautical data JSON.

import assert from "node:assert/strict";
import { test } from "node:test";

import { readAirspace } from "./airspace_reader.js";

function validDocument() {
  return {
    aerodromes: [{ name: "APTW", latitude_deg: 60, longitude_deg: 17 }],
    airspace_volumes: [
      {
        name: "CTR-W",
        type: "CTR",
        class: "D",
        ansp: "ANSP-WEST",
        unit: "TWR",
        circle: {
          centre: { latitude_deg: 60, longitude_deg: 17 },
          radius_nm: 10,
        },
        upper_flight_level: 25,
        upper_text: "2500 FT AMSL",
        lower_flight_level: 0,
        lower_text: "SFC",
      },
      {
        name: "CTA-W",
        type: "CTA",
        class: "C",
        ansp: "ANSP-WEST",
        unit: "ACC",
        polygon: [
          { latitude_deg: 62.5, longitude_deg: 15 },
          { latitude_deg: 62.5, longitude_deg: 25 },
          { latitude_deg: 57.5, longitude_deg: 25 },
        ],
        upper_flight_level: 660,
        upper_text: "UNL",
        lower_flight_level: 95,
        lower_text: "FL 95",
      },
    ],
  };
}

function assertRejected(document, expectedError) {
  const result = readAirspace(JSON.stringify(document));
  assert.equal(result.succeeded, false);
  assert.match(result.error, expectedError);
}

test("a valid document is read", () => {
  const result = readAirspace(JSON.stringify(validDocument()));
  assert.equal(result.succeeded, true);

  const { aerodromes, volumes } = result.value;
  assert.deepEqual(aerodromes, [
    { name: "APTW", position: { latitudeDeg: 60, longitudeDeg: 17 } },
  ]);
  assert.deepEqual(volumes[0], {
    name: "CTR-W",
    type: "CTR",
    airspaceClass: "D",
    ansp: "ANSP-WEST",
    unit: "TWR",
    lateralLimit: {
      shape: "circle",
      centre: { latitudeDeg: 60, longitudeDeg: 17 },
      radiusNm: 10,
    },
    upperFlightLevel: 25,
    upperText: "2500 FT AMSL",
    lowerFlightLevel: 0,
    lowerText: "SFC",
  });
  assert.equal(volumes[1].lateralLimit.shape, "polygon");
  assert.equal(volumes[1].lateralLimit.corners.length, 3);
});

test("empty lists are valid", () => {
  const result = readAirspace('{"aerodromes": [], "airspace_volumes": []}');
  assert.deepEqual(result, {
    succeeded: true,
    value: { aerodromes: [], volumes: [] },
  });
});

test("text that is not JSON is rejected", () => {
  const result = readAirspace('{"aerodromes": [');
  assert.equal(result.succeeded, false);
  assert.match(result.error, /not valid JSON/);
});

test("missing lists are rejected", () => {
  assertRejected([], /not an object/);
  assertRejected({ airspace_volumes: [] }, /no list of aerodromes/);
  assertRejected({ aerodromes: [] }, /no list of airspace volumes/);
});

test("an aerodrome that is null or has an invalid position is rejected", () => {
  const document = validDocument();
  document.aerodromes[0].latitude_deg = 90.5;
  assertRejected(document, /aerodrome APTW: invalid position/);

  document.aerodromes[0] = null;
  assertRejected(document, /aerodrome number 1: not an object/);
});

test("each invalid volume field is rejected and names the volume", () => {
  const invalidFields = [
    ["type", "FIR", /CTR-W: invalid type/],
    ["class", "H", /CTR-W: invalid class/],
    ["ansp", "", /CTR-W: invalid ANSP/],
    ["unit", undefined, /CTR-W: invalid unit/],
    ["circle", undefined, /CTR-W: needs either a circle or a polygon/],
    ["circle", { radius_nm: 10 }, /CTR-W: invalid circle/],
    ["polygon", [], /CTR-W: needs either a circle or a polygon/],
    ["upper_flight_level", "25", /CTR-W: invalid upper flight level/],
    ["lower_flight_level", -1, /CTR-W: invalid lower flight level/],
    ["lower_flight_level", 25, /CTR-W: lower limit is not below upper limit/],
    ["upper_text", "", /CTR-W: invalid upper limit text/],
    ["lower_text", 0, /CTR-W: invalid lower limit text/],
  ];
  for (const [field, value, expectedError] of invalidFields) {
    const document = validDocument();
    document.airspace_volumes[0][field] = value;
    assertRejected(document, expectedError);
  }
});

test("a polygon with two corners is rejected", () => {
  const document = validDocument();
  document.airspace_volumes[1].polygon.pop();
  assertRejected(document, /CTA-W: invalid polygon/);
});

test("a repeated name is rejected", () => {
  const document = validDocument();
  document.aerodromes[0].name = "CTR-W";
  assertRejected(document, /name CTR-W is not unique/);
});

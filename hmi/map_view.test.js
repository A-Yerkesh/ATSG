// Tests of the visible part of the map.

import assert from "node:assert/strict";
import { test } from "node:test";

import {
  chooseScaleBarNm,
  fitView,
  panView,
  resizeView,
  toMapPoint,
  toPixel,
  zoomView,
} from "./map_view.js";

const TOLERANCE = 1e-9;

const VIEW = {
  centre: { eastNm: 100, northNm: 50 },
  pixelsPerNm: 2,
  widthPx: 800,
  heightPx: 600,
};

function assertClose(actual, expected) {
  assert.ok(
    Math.abs(actual - expected) < TOLERANCE,
    `${actual} is not close to ${expected}`,
  );
}

test("the centre of the map is shown in the middle of the screen", () => {
  assert.deepEqual(toPixel(VIEW.centre, VIEW), { x: 400, y: 300 });
});

test("east is to the right and north is up", () => {
  assert.deepEqual(toPixel({ eastNm: 110, northNm: 70 }, VIEW), {
    x: 420,
    y: 260,
  });
});

test("converting a pixel to the map and back returns the same pixel", () => {
  assert.deepEqual(toPixel(toMapPoint({ x: 30, y: 580 }, VIEW), VIEW), {
    x: 30,
    y: 580,
  });
});

test("a fitted view is centred on the area and shows all of it", () => {
  const southWest = { eastNm: -300, northNm: -150 };
  const northEast = { eastNm: 300, northNm: 150 };
  const view = fitView(southWest, northEast, 1200, 400);

  assert.deepEqual(view.centre, { eastNm: 0, northNm: 0 });
  // The height is the tighter limit: 0.9 * 400 px / 300 NM.
  assertClose(view.pixelsPerNm, 1.2);
});

test("a fitted view of a single point has a limited scale", () => {
  const point = { eastNm: 0, northNm: 0 };
  assert.equal(fitView(point, point, 800, 600).pixelsPerNm, 100);
});

test("a dragged point follows the cursor", () => {
  const point = toMapPoint({ x: 200, y: 200 }, VIEW);
  const pixel = toPixel(point, panView(VIEW, 35, -20));
  assertClose(pixel.x, 235);
  assertClose(pixel.y, 180);
});

test("zooming keeps the point under the cursor in place", () => {
  const cursor = { x: 650, y: 120 };
  const point = toMapPoint(cursor, VIEW);
  const zoomed = zoomView(VIEW, 1.5, cursor);
  const pixel = toPixel(point, zoomed);

  assert.equal(zoomed.pixelsPerNm, 3);
  assertClose(pixel.x, cursor.x);
  assertClose(pixel.y, cursor.y);
});

test("zooming stops at the smallest and the largest scale", () => {
  const cursor = { x: 0, y: 0 };
  assert.equal(zoomView(VIEW, 1e6, cursor).pixelsPerNm, 100);
  assert.equal(zoomView(VIEW, 1e-6, cursor).pixelsPerNm, 0.2);
});

test("resizing keeps the centre and the scale", () => {
  assert.deepEqual(resizeView(VIEW, 1000, 700), {
    ...VIEW,
    widthPx: 1000,
    heightPx: 700,
  });
});

test("the scale bar is the longest round distance that fits", () => {
  assert.equal(chooseScaleBarNm(VIEW, 150), 50);
  assert.equal(chooseScaleBarNm({ ...VIEW, pixelsPerNm: 100 }, 50), 1);
});

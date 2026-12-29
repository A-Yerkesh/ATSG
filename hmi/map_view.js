// The part of the flat map visible on the screen: its centre, scale and size.
// Screen coordinates start at the top left, x to the right and y downwards.

const MINIMUM_PIXELS_PER_NM = 0.2;
const MAXIMUM_PIXELS_PER_NM = 100;

// Share of the screen that a fitted area may fill, leaving a margin.
const FITTED_SHARE = 0.9;

const SCALE_BAR_LENGTHS_NM = [500, 200, 100, 50, 20, 10, 5, 2, 1];

function limitScale(pixelsPerNm) {
  return Math.min(
    MAXIMUM_PIXELS_PER_NM,
    Math.max(MINIMUM_PIXELS_PER_NM, pixelsPerNm),
  );
}

// Returns a view that shows the whole area between two opposite corners.
export function fitView(southWest, northEast, widthPx, heightPx) {
  const areaWidthNm = northEast.eastNm - southWest.eastNm;
  const areaHeightNm = northEast.northNm - southWest.northNm;
  return {
    centre: {
      eastNm: (southWest.eastNm + northEast.eastNm) / 2,
      northNm: (southWest.northNm + northEast.northNm) / 2,
    },
    pixelsPerNm: limitScale(
      FITTED_SHARE *
        Math.min(widthPx / areaWidthNm, heightPx / areaHeightNm),
    ),
    widthPx,
    heightPx,
  };
}

// Returns the screen pixel that shows a point of the map.
export function toPixel(point, view) {
  return {
    x:
      view.widthPx / 2 + (point.eastNm - view.centre.eastNm) * view.pixelsPerNm,
    y:
      view.heightPx / 2 -
      (point.northNm - view.centre.northNm) * view.pixelsPerNm,
  };
}

// Returns the point of the map shown at a screen pixel.
export function toMapPoint(pixel, view) {
  return {
    eastNm:
      view.centre.eastNm + (pixel.x - view.widthPx / 2) / view.pixelsPerNm,
    northNm:
      view.centre.northNm - (pixel.y - view.heightPx / 2) / view.pixelsPerNm,
  };
}

// Returns the view after the map is dragged by a number of pixels.
export function panView(view, rightPx, downPx) {
  return {
    ...view,
    centre: {
      eastNm: view.centre.eastNm - rightPx / view.pixelsPerNm,
      northNm: view.centre.northNm + downPx / view.pixelsPerNm,
    },
  };
}

// Returns the view enlarged by a factor, keeping the point under a pixel in
// place.
export function zoomView(view, factor, pixel) {
  const fixedPoint = toMapPoint(pixel, view);
  const pixelsPerNm = limitScale(view.pixelsPerNm * factor);
  return {
    ...view,
    pixelsPerNm,
    centre: {
      eastNm: fixedPoint.eastNm - (pixel.x - view.widthPx / 2) / pixelsPerNm,
      northNm: fixedPoint.northNm + (pixel.y - view.heightPx / 2) / pixelsPerNm,
    },
  };
}

// Returns the view for a new screen size, with the same centre and scale.
export function resizeView(view, widthPx, heightPx) {
  return { ...view, widthPx, heightPx };
}

// Returns the longest round distance in NM that fits a width on the screen.
export function chooseScaleBarNm(view, maximumWidthPx) {
  const shortestNm = SCALE_BAR_LENGTHS_NM[SCALE_BAR_LENGTHS_NM.length - 1];
  return (
    SCALE_BAR_LENGTHS_NM.find(
      (lengthNm) => lengthNm * view.pixelsPerNm <= maximumWidthPx,
    ) ?? shortestNm
  );
}

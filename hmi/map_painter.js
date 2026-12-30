// Draws the airspace map on a canvas.

import { chooseScaleBarNm, toPixel } from "./map_view.js";
import { toPoint } from "./projection.js";

const BACKGROUND_COLOUR = "#1f1c19";
const AERODROME_COLOUR = "#d0c4b2";
const SIGNIFICANT_POINT_COLOUR = "#9c9083";
const ROUTE_COLOUR = "#a0674f";
const ROUTE_DASH_PX = [4, 4];
const SCALE_BAR_COLOUR = "#9c9083";
const LABEL_FONT = "11px monospace";
const LABEL_LINE_HEIGHT_PX = 14;
const LABEL_GAP_PX = 8;

const BOUNDARY_STYLES = {
  CTA: { colour: "#85786a", dashPx: [], widthPx: 1 },
  TMA: { colour: "#a08a68", dashPx: [8, 4], widthPx: 1 },
  CTR: { colour: "#c4ad8a", dashPx: [], widthPx: 1 },
};

const AERODROME_SYMBOL_RADIUS_PX = 3;

// Corners of the triangle around a significant point, from its centre.
const SIGNIFICANT_POINT_TOP_PX = 6;
const SIGNIFICANT_POINT_BOTTOM_PX = 3;
const SIGNIFICANT_POINT_HALF_WIDTH_PX = 5;

const SCALE_BAR_MAXIMUM_WIDTH_PX = 150;
const SCALE_BAR_MARGIN_PX = 24;
const SCALE_BAR_TICK_PX = 5;

const FULL_TURN_RAD = 2 * Math.PI;

function drawBackground(context, view) {
  context.fillStyle = BACKGROUND_COLOUR;
  context.fillRect(0, 0, view.widthPx, view.heightPx);
}

// Draws lines of text one below another, starting at a pixel.
function drawLabel(context, lines, pixel, colour, alignment) {
  context.font = LABEL_FONT;
  context.fillStyle = colour;
  context.textAlign = alignment;
  context.textBaseline = "top";
  lines.forEach((line, index) => {
    context.fillText(line, pixel.x, pixel.y + index * LABEL_LINE_HEIGHT_PX);
  });
}

// Groups volumes that have the same lateral limit, one above another.
function groupByOutline(volumes) {
  const groups = new Map();
  for (const volume of volumes) {
    const outline = JSON.stringify(volume.lateralLimit);
    groups.set(outline, [...(groups.get(outline) ?? []), volume]);
  }
  return [...groups.values()];
}

function drawCircle(context, centre, radiusPx) {
  context.beginPath();
  context.arc(centre.x, centre.y, radiusPx, 0, FULL_TURN_RAD);
  context.stroke();
}

function drawPolygon(context, corners) {
  context.beginPath();
  corners.forEach((corner) => context.lineTo(corner.x, corner.y));
  context.closePath();
  context.stroke();
}

// Draws one outline and the names of all volumes that share it.
function drawOutline(context, view, volumes, referencePosition) {
  const [{ type, lateralLimit }] = volumes;
  const style = BOUNDARY_STYLES[type];
  const names = volumes.map((volume) => volume.name);
  const positionToPixel = (position) =>
    toPixel(toPoint(position, referencePosition), view);

  context.strokeStyle = style.colour;
  context.lineWidth = style.widthPx;
  context.setLineDash(style.dashPx);

  if (lateralLimit.shape === "circle") {
    const centre = positionToPixel(lateralLimit.centre);
    const radiusPx = lateralLimit.radiusNm * view.pixelsPerNm;
    const labelPixel = { x: centre.x, y: centre.y + radiusPx + LABEL_GAP_PX };
    drawCircle(context, centre, radiusPx);
    drawLabel(context, names, labelPixel, style.colour, "center");
  } else {
    const corners = lateralLimit.corners.map(positionToPixel);
    const labelPixel = {
      x: corners[0].x + LABEL_GAP_PX,
      y: corners[0].y + LABEL_GAP_PX,
    };
    drawPolygon(context, corners);
    drawLabel(context, names, labelPixel, style.colour, "left");
  }
  context.setLineDash([]);
}

function drawAerodrome(context, view, aerodrome, referencePosition) {
  const pixel = toPixel(toPoint(aerodrome.position, referencePosition), view);
  context.fillStyle = AERODROME_COLOUR;
  context.beginPath();
  context.arc(
    pixel.x,
    pixel.y,
    AERODROME_SYMBOL_RADIUS_PX,
    0,
    FULL_TURN_RAD,
  );
  context.fill();

  const labelPixel = { x: pixel.x + LABEL_GAP_PX, y: pixel.y + LABEL_GAP_PX };
  drawLabel(context, [aerodrome.name], labelPixel, AERODROME_COLOUR, "left");
}

// Draws a significant point as an outlined triangle with its name.
function drawSignificantPoint(
  context,
  view,
  significantPoint,
  referencePosition,
) {
  const pixel = toPixel(
    toPoint(significantPoint.position, referencePosition),
    view,
  );
  const leftPx = pixel.x - SIGNIFICANT_POINT_HALF_WIDTH_PX;
  const rightPx = pixel.x + SIGNIFICANT_POINT_HALF_WIDTH_PX;
  const topPx = pixel.y - SIGNIFICANT_POINT_TOP_PX;
  const bottomPx = pixel.y + SIGNIFICANT_POINT_BOTTOM_PX;

  context.strokeStyle = SIGNIFICANT_POINT_COLOUR;
  context.lineWidth = 1;
  drawPolygon(context, [
    { x: pixel.x, y: topPx },
    { x: rightPx, y: bottomPx },
    { x: leftPx, y: bottomPx },
  ]);

  const labelPixel = { x: pixel.x + LABEL_GAP_PX, y: pixel.y + LABEL_GAP_PX };
  drawLabel(
    context,
    [significantPoint.name],
    labelPixel,
    SIGNIFICANT_POINT_COLOUR,
    "left",
  );
}

// Draws a bar at the bottom left that shows a round distance in NM.
function drawScaleBar(context, view) {
  const lengthNm = chooseScaleBarNm(view, SCALE_BAR_MAXIMUM_WIDTH_PX);
  const lengthPx = lengthNm * view.pixelsPerNm;
  const leftPx = SCALE_BAR_MARGIN_PX;
  const bottomPx = view.heightPx - SCALE_BAR_MARGIN_PX;

  context.strokeStyle = SCALE_BAR_COLOUR;
  context.lineWidth = 1;
  context.beginPath();
  context.moveTo(leftPx, bottomPx - SCALE_BAR_TICK_PX);
  context.lineTo(leftPx, bottomPx);
  context.lineTo(leftPx + lengthPx, bottomPx);
  context.lineTo(leftPx + lengthPx, bottomPx - SCALE_BAR_TICK_PX);
  context.stroke();

  const labelPixel = {
    x: leftPx,
    y: bottomPx - SCALE_BAR_TICK_PX - LABEL_LINE_HEIGHT_PX,
  };
  drawLabel(context, [`${lengthNm} NM`], labelPixel, SCALE_BAR_COLOUR, "left");
}

// Draws a route as straight lines between its positions.
function drawRoute(context, view, route, referencePosition) {
  context.strokeStyle = ROUTE_COLOUR;
  context.lineWidth = 1;
  context.setLineDash(ROUTE_DASH_PX);
  context.beginPath();
  for (const position of route.positions) {
    const pixel = toPixel(toPoint(position, referencePosition), view);
    context.lineTo(pixel.x, pixel.y);
  }
  context.stroke();
  context.setLineDash([]);
}

// Draws the whole map: boundaries, routes, significant points, aerodromes
// and the scale bar.
export function drawMap(context, view, airspace, routes, referencePosition) {
  drawBackground(context, view);
  for (const volumes of groupByOutline(airspace.volumes)) {
    drawOutline(context, view, volumes, referencePosition);
  }
  for (const route of routes) {
    drawRoute(context, view, route, referencePosition);
  }
  for (const significantPoint of airspace.significantPoints) {
    drawSignificantPoint(context, view, significantPoint, referencePosition);
  }
  for (const aerodrome of airspace.aerodromes) {
    drawAerodrome(context, view, aerodrome, referencePosition);
  }
  drawScaleBar(context, view);
}

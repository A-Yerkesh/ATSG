// Starts the air situation display: loads the airspace and the routes, draws
// the map and reacts to the mouse.

import { findCentre, findExtent, findVolumesAt } from "./airspace_query.js";
import { readAirspace } from "./airspace_reader.js";
import { drawMap } from "./map_painter.js";
import {
  fitView,
  panView,
  resizeView,
  toMapPoint,
  zoomView,
} from "./map_view.js";
import { toPoint, toPosition } from "./projection.js";
import { readRoutes } from "./route_reader.js";

const AIRSPACE_URL = "../data/airspace.json";
const ROUTES_URL = "../data/routes.json";

const ZOOM_PER_WHEEL_PIXEL = 0.0015;
const PIXELS_PER_WHEEL_LINE = 16;

const POSITION_DECIMALS = 4;
const NAME_COLUMN_LENGTH = 14;
const CLASS_COLUMN_LENGTH = 3;
const UNIT_COLUMN_LENGTH = 5;

const canvas = document.getElementById("map");
const readout = document.getElementById("readout");
const errorMessage = document.getElementById("error");

function showError(text) {
  errorMessage.textContent = text;
  errorMessage.hidden = false;
}

// Returns the text of a file on the server.
async function loadText(url) {
  try {
    const response = await fetch(url, { cache: "no-store" });
    return response.ok
      ? { succeeded: true, value: await response.text() }
      : { succeeded: false, error: `the server answered ${response.status}` };
  } catch (exception) {
    if (!(exception instanceof TypeError)) throw exception;
    return { succeeded: false, error: "the file could not be loaded" };
  }
}

function formatPosition({ latitudeDeg, longitudeDeg }) {
  const latitude = Math.abs(latitudeDeg).toFixed(POSITION_DECIMALS);
  const longitude = Math.abs(longitudeDeg).toFixed(POSITION_DECIMALS);
  return (
    `${latitude}° ${latitudeDeg < 0 ? "S" : "N"}  ` +
    `${longitude}° ${longitudeDeg < 0 ? "W" : "E"}`
  );
}

function formatVolume(volume) {
  return (
    volume.name.padEnd(NAME_COLUMN_LENGTH) +
    volume.airspaceClass.padEnd(CLASS_COLUMN_LENGTH) +
    volume.unit.padEnd(UNIT_COLUMN_LENGTH) +
    `${volume.lowerText} - ${volume.upperText}`
  );
}

// Shows a position and the volumes above and below it.
function showReadout(position, airspace, referencePosition) {
  const volumes = findVolumesAt(position, airspace.volumes, referencePosition);
  const volumeLines =
    volumes.length > 0 ? volumes.map(formatVolume) : ["Uncontrolled, class G"];
  readout.textContent = [formatPosition(position), "", ...volumeLines].join(
    "\n",
  );
  readout.hidden = false;
}

// Gives the canvas as many pixels as the screen really has, so that lines
// and text are sharp.
function prepareCanvas(context) {
  const pixelRatio = window.devicePixelRatio;
  canvas.width = Math.round(window.innerWidth * pixelRatio);
  canvas.height = Math.round(window.innerHeight * pixelRatio);
  context.setTransform(pixelRatio, 0, 0, pixelRatio, 0, 0);
}

// Shows the map and keeps it up to date while the user moves and zooms it.
function runDisplay(airspace, routes, extent) {
  const context = canvas.getContext("2d");
  const referencePosition = findCentre(extent);
  let view = fitView(
    toPoint(extent.southWest, referencePosition),
    toPoint(extent.northEast, referencePosition),
    window.innerWidth,
    window.innerHeight,
  );

  const redraw = () =>
    drawMap(context, view, airspace, routes, referencePosition);
  const updateReadout = (event) => {
    const point = toMapPoint({ x: event.clientX, y: event.clientY }, view);
    showReadout(
      toPosition(point, referencePosition),
      airspace,
      referencePosition,
    );
  };

  canvas.addEventListener("pointerdown", (event) => {
    canvas.setPointerCapture(event.pointerId);
  });

  canvas.addEventListener("pointermove", (event) => {
    if (canvas.hasPointerCapture(event.pointerId)) {
      view = panView(view, event.movementX, event.movementY);
      redraw();
    }
    updateReadout(event);
  });

  canvas.addEventListener("pointerleave", () => {
    readout.hidden = true;
  });

  canvas.addEventListener(
    "wheel",
    (event) => {
      event.preventDefault();
      const scrolledPx =
        event.deltaMode === WheelEvent.DOM_DELTA_LINE
          ? event.deltaY * PIXELS_PER_WHEEL_LINE
          : event.deltaY;
      const factor = Math.exp(-scrolledPx * ZOOM_PER_WHEEL_PIXEL);
      view = zoomView(view, factor, { x: event.clientX, y: event.clientY });
      redraw();
      updateReadout(event);
    },
    { passive: false },
  );

  window.addEventListener("resize", () => {
    view = resizeView(view, window.innerWidth, window.innerHeight);
    prepareCanvas(context);
    redraw();
  });

  prepareCanvas(context);
  redraw();
}

async function start() {
  const file = await loadText(AIRSPACE_URL);
  if (!file.succeeded) {
    showError(`${AIRSPACE_URL}: ${file.error}`);
    return;
  }

  const airspace = readAirspace(file.value);
  if (!airspace.succeeded) {
    showError(`${AIRSPACE_URL}: ${airspace.error}`);
    return;
  }

  const extent = findExtent(airspace.value);
  if (extent === null) {
    showError(`${AIRSPACE_URL}: no aerodromes or airspace volumes`);
    return;
  }

  const routeFile = await loadText(ROUTES_URL);
  if (!routeFile.succeeded) {
    showError(`${ROUTES_URL}: ${routeFile.error}`);
    return;
  }

  const routes = readRoutes(routeFile.value, airspace.value);
  if (!routes.succeeded) {
    showError(`${ROUTES_URL}: ${routes.error}`);
    return;
  }

  runDisplay(airspace.value, routes.value, extent);
}

await start();

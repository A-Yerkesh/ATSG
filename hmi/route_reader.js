// Reads the routes between aerodromes from the route JSON and rejects data
// that does not follow the format or does not match the airspace.

import {
  findListError,
  findRepeatedName,
  isName,
  isObject,
  parseJson,
} from "./json_utilities.js";

// Returns the positions of aerodromes or significant points by their names.
function toPositionsByName(namedPositions) {
  return new Map(namedPositions.map(({ name, position }) => [name, position]));
}

// Returns the first problem of the points of a route, or null if all are
// valid.
function findPointsError(points, pointPositions) {
  if (!Array.isArray(points)) return "no list of points";
  for (const [index, point] of points.entries()) {
    if (!isName(point)) return `invalid name of point number ${index + 1}`;
    if (!pointPositions.has(point)) return `unknown point ${point}`;
    if (points.indexOf(point) !== index) return `point ${point} is repeated`;
  }
  return null;
}

// Returns the first problem of a route, or null if it is valid.
function findRouteError(route, aerodromePositions, pointPositions) {
  if (!isObject(route)) return "not an object";
  if (!isName(route.name)) return "invalid name";
  if (!isName(route.departure)) return "invalid departure";
  if (!aerodromePositions.has(route.departure)) {
    return `unknown departure aerodrome ${route.departure}`;
  }
  if (!isName(route.destination)) return "invalid destination";
  if (!aerodromePositions.has(route.destination)) {
    return `unknown destination aerodrome ${route.destination}`;
  }
  return findPointsError(route.points, pointPositions);
}

// Returns the first problem of the whole document, or null if it is valid.
function findDocumentError(document, aerodromePositions, pointPositions) {
  if (!isObject(document)) return "the document is not an object";
  if (!Array.isArray(document.routes)) return "no list of routes";

  const routeError = findListError(document.routes, "route", (route) =>
    findRouteError(route, aerodromePositions, pointPositions),
  );
  if (routeError !== null) return routeError;

  const repeatedName = findRepeatedName(document.routes);
  return repeatedName === null ? null : `name ${repeatedName} is not unique`;
}

// Returns the routes described by a JSON text, each with its name and its
// positions in the order they are flown, both aerodromes included.
export function readRoutes(text, airspace) {
  const document = parseJson(text);
  if (!document.succeeded) return document;

  const aerodromePositions = toPositionsByName(airspace.aerodromes);
  const pointPositions = toPositionsByName(airspace.significantPoints);
  const error = findDocumentError(
    document.value,
    aerodromePositions,
    pointPositions,
  );
  if (error !== null) return { succeeded: false, error };

  return {
    succeeded: true,
    value: document.value.routes.map((route) => ({
      name: route.name,
      positions: [
        aerodromePositions.get(route.departure),
        ...route.points.map((point) => pointPositions.get(point)),
        aerodromePositions.get(route.destination),
      ],
    })),
  };
}

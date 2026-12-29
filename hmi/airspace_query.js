// Answers geometric questions about the airspace: its extent and the
// volumes at a position.

import {
  NM_PER_DEGREE,
  nmPerDegreeOfLongitude,
  toPoint,
} from "./projection.js";

function isInsideCircle(point, centre, radiusNm) {
  const distanceNm = Math.hypot(
    point.eastNm - centre.eastNm,
    point.northNm - centre.northNm,
  );
  return distanceNm < radiusNm;
}

// Returns true if the edge between two corners lies directly east of a point.
function isEdgeEastOfPoint(point, corner, nextCorner) {
  const spansPoint =
    corner.northNm > point.northNm !== nextCorner.northNm > point.northNm;
  if (!spansPoint) return false;

  const fractionAlongEdge =
    (point.northNm - corner.northNm) / (nextCorner.northNm - corner.northNm);
  const edgeEastNm =
    corner.eastNm + fractionAlongEdge * (nextCorner.eastNm - corner.eastNm);
  return point.eastNm < edgeEastNm;
}

// Returns true if a point lies inside a polygon.
function isInsidePolygon(point, corners) {
  const edgesToTheEast = corners.filter((corner, index) =>
    isEdgeEastOfPoint(point, corner, corners[(index + 1) % corners.length]),
  );
  return edgesToTheEast.length % 2 === 1;
}

function isInsideLateralLimit(point, lateralLimit, referencePosition) {
  if (lateralLimit.shape === "circle") {
    const centre = toPoint(lateralLimit.centre, referencePosition);
    return isInsideCircle(point, centre, lateralLimit.radiusNm);
  }
  const corners = lateralLimit.corners.map((corner) =>
    toPoint(corner, referencePosition),
  );
  return isInsidePolygon(point, corners);
}

// Returns the volumes above and below a position, highest first.
export function findVolumesAt(position, volumes, referencePosition) {
  const point = toPoint(position, referencePosition);
  return volumes
    .filter((volume) =>
      isInsideLateralLimit(point, volume.lateralLimit, referencePosition),
    )
    .sort((first, second) => second.upperFlightLevel - first.upperFlightLevel);
}

// Returns the south-west and north-east corners of the area around a circle.
function findCircleCorners({ centre, radiusNm }) {
  const heightDeg = radiusNm / NM_PER_DEGREE;
  const widthDeg = radiusNm / nmPerDegreeOfLongitude(centre.latitudeDeg);
  return [
    {
      latitudeDeg: centre.latitudeDeg - heightDeg,
      longitudeDeg: centre.longitudeDeg - widthDeg,
    },
    {
      latitudeDeg: centre.latitudeDeg + heightDeg,
      longitudeDeg: centre.longitudeDeg + widthDeg,
    },
  ];
}

// Returns the smallest area that contains all aerodromes and volumes, or
// null if there are none.
export function findExtent({ aerodromes, volumes }) {
  const positions = [
    ...aerodromes.map((aerodrome) => aerodrome.position),
    ...volumes.flatMap(({ lateralLimit }) =>
      lateralLimit.shape === "circle"
        ? findCircleCorners(lateralLimit)
        : lateralLimit.corners,
    ),
  ];
  if (positions.length === 0) return null;

  const latitudesDeg = positions.map((position) => position.latitudeDeg);
  const longitudesDeg = positions.map((position) => position.longitudeDeg);
  return {
    southWest: {
      latitudeDeg: Math.min(...latitudesDeg),
      longitudeDeg: Math.min(...longitudesDeg),
    },
    northEast: {
      latitudeDeg: Math.max(...latitudesDeg),
      longitudeDeg: Math.max(...longitudesDeg),
    },
  };
}

// Returns the position in the middle of an area.
export function findCentre({ southWest, northEast }) {
  return {
    latitudeDeg: (southWest.latitudeDeg + northEast.latitudeDeg) / 2,
    longitudeDeg: (southWest.longitudeDeg + northEast.longitudeDeg) / 2,
  };
}

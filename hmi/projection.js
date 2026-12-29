// Flat map of the Earth's surface: converts between WGS84 positions and
// distances in NM east and north of a reference position.

export const NM_PER_DEGREE = 60;

const RADIANS_PER_DEGREE = Math.PI / 180;

// Returns the length in NM of one degree of longitude at a latitude.
export function nmPerDegreeOfLongitude(latitudeDeg) {
  return NM_PER_DEGREE * Math.cos(latitudeDeg * RADIANS_PER_DEGREE);
}

// Returns the point on the flat map for a WGS84 position.
export function toPoint(position, referencePosition) {
  const longitudeScale = nmPerDegreeOfLongitude(referencePosition.latitudeDeg);
  return {
    eastNm:
      (position.longitudeDeg - referencePosition.longitudeDeg) * longitudeScale,
    northNm:
      (position.latitudeDeg - referencePosition.latitudeDeg) * NM_PER_DEGREE,
  };
}

// Returns the WGS84 position for a point on the flat map.
export function toPosition(point, referencePosition) {
  const longitudeScale = nmPerDegreeOfLongitude(referencePosition.latitudeDeg);
  return {
    latitudeDeg: referencePosition.latitudeDeg + point.northNm / NM_PER_DEGREE,
    longitudeDeg: referencePosition.longitudeDeg + point.eastNm / longitudeScale,
  };
}

// Reads the aerodromes, airspace volumes and significant points from the
// aeronautical data JSON and rejects data that does not follow the format.

const NAME_PATTERN = /^[A-Z0-9-]{1,24}$/;
const VOLUME_TYPES = ["CTR", "TMA", "CTA"];
const AIRSPACE_CLASSES = ["A", "B", "C", "D", "E", "F", "G"];
const UNITS = ["TWR", "APP", "ACC"];

const MAXIMUM_LATITUDE_DEG = 90;
const MAXIMUM_LONGITUDE_DEG = 180;
const MAXIMUM_FLIGHT_LEVEL = 660;
const MINIMUM_RADIUS_NM = 1;
const MAXIMUM_RADIUS_NM = 500;
const MINIMUM_CORNERS = 3;
const MAXIMUM_CORNERS = 20;

function isObject(value) {
  return typeof value === "object" && value !== null && !Array.isArray(value);
}

function isName(value) {
  return typeof value === "string" && NAME_PATTERN.test(value);
}

function isNumberBetween(value, minimum, maximum) {
  return Number.isFinite(value) && value >= minimum && value <= maximum;
}

function isNonEmptyText(value) {
  return typeof value === "string" && value.length > 0;
}

function isPosition(value) {
  return (
    isObject(value) &&
    isNumberBetween(
      value.latitude_deg,
      -MAXIMUM_LATITUDE_DEG,
      MAXIMUM_LATITUDE_DEG,
    ) &&
    isNumberBetween(
      value.longitude_deg,
      -MAXIMUM_LONGITUDE_DEG,
      MAXIMUM_LONGITUDE_DEG,
    )
  );
}

function isCircle(value) {
  return (
    isObject(value) &&
    isPosition(value.centre) &&
    Number.isInteger(value.radius_nm) &&
    isNumberBetween(value.radius_nm, MINIMUM_RADIUS_NM, MAXIMUM_RADIUS_NM)
  );
}

function isPolygon(value) {
  return (
    Array.isArray(value) &&
    value.length >= MINIMUM_CORNERS &&
    value.length <= MAXIMUM_CORNERS &&
    value.every(isPosition)
  );
}

// Returns the first problem of an object with a name and a position, such as
// an aerodrome, or null if it is valid.
function findNamedPositionError(value) {
  if (!isObject(value)) return "not an object";
  if (!isName(value.name)) return "invalid name";
  if (!isPosition(value)) return "invalid position";
  return null;
}

// Returns the first problem of an airspace volume, or null if it is valid.
function findVolumeError(volume) {
  if (!isObject(volume)) return "not an object";
  if (!isName(volume.name)) return "invalid name";
  if (!VOLUME_TYPES.includes(volume.type)) return "invalid type";
  if (!AIRSPACE_CLASSES.includes(volume.class)) return "invalid class";
  if (!isName(volume.ansp)) return "invalid ANSP";
  if (!UNITS.includes(volume.unit)) return "invalid unit";

  const hasCircle = volume.circle !== undefined;
  const hasPolygon = volume.polygon !== undefined;
  if (hasCircle === hasPolygon) return "needs either a circle or a polygon";
  if (hasCircle && !isCircle(volume.circle)) return "invalid circle";
  if (hasPolygon && !isPolygon(volume.polygon)) return "invalid polygon";

  if (!isNumberBetween(volume.upper_flight_level, 0, MAXIMUM_FLIGHT_LEVEL)) {
    return "invalid upper flight level";
  }
  if (!isNumberBetween(volume.lower_flight_level, 0, MAXIMUM_FLIGHT_LEVEL)) {
    return "invalid lower flight level";
  }
  if (volume.lower_flight_level >= volume.upper_flight_level) {
    return "lower limit is not below upper limit";
  }
  if (!isNonEmptyText(volume.upper_text)) return "invalid upper limit text";
  if (!isNonEmptyText(volume.lower_text)) return "invalid lower limit text";
  return null;
}

// Returns the first problem in a list, or null if every item is valid.
function findListError(items, itemKind, findItemError) {
  for (const [index, item] of items.entries()) {
    const error = findItemError(item);
    if (error !== null) {
      const label = isName(item?.name) ? item.name : `number ${index + 1}`;
      return `${itemKind} ${label}: ${error}`;
    }
  }
  return null;
}

// Returns the first name that occurs more than once, or null if none does.
function findRepeatedName(items) {
  const names = new Set();
  for (const { name } of items) {
    if (names.has(name)) return name;
    names.add(name);
  }
  return null;
}

// Returns the first problem of the whole document, or null if it is valid.
function findDocumentError(document) {
  if (!isObject(document)) return "the document is not an object";
  if (!Array.isArray(document.aerodromes)) return "no list of aerodromes";
  if (!Array.isArray(document.airspace_volumes)) {
    return "no list of airspace volumes";
  }
  if (!Array.isArray(document.significant_points)) {
    return "no list of significant points";
  }

  const itemError =
    findListError(document.aerodromes, "aerodrome", findNamedPositionError) ??
    findListError(
      document.airspace_volumes,
      "airspace volume",
      findVolumeError,
    ) ??
    findListError(
      document.significant_points,
      "significant point",
      findNamedPositionError,
    );
  if (itemError !== null) return itemError;

  const repeatedName = findRepeatedName([
    ...document.aerodromes,
    ...document.airspace_volumes,
    ...document.significant_points,
  ]);
  return repeatedName === null ? null : `name ${repeatedName} is not unique`;
}

function toPosition(value) {
  return {
    latitudeDeg: value.latitude_deg,
    longitudeDeg: value.longitude_deg,
  };
}

function toNamedPosition(value) {
  return { name: value.name, position: toPosition(value) };
}

function toVolume(volume) {
  const lateralLimit =
    volume.circle !== undefined
      ? {
          shape: "circle",
          centre: toPosition(volume.circle.centre),
          radiusNm: volume.circle.radius_nm,
        }
      : { shape: "polygon", corners: volume.polygon.map(toPosition) };

  return {
    name: volume.name,
    type: volume.type,
    airspaceClass: volume.class,
    ansp: volume.ansp,
    unit: volume.unit,
    lateralLimit,
    upperFlightLevel: volume.upper_flight_level,
    upperText: volume.upper_text,
    lowerFlightLevel: volume.lower_flight_level,
    lowerText: volume.lower_text,
  };
}

function parseJson(text) {
  try {
    return { succeeded: true, value: JSON.parse(text) };
  } catch (exception) {
    if (!(exception instanceof SyntaxError)) throw exception;
    return { succeeded: false, error: `not valid JSON: ${exception.message}` };
  }
}

// Returns the aerodromes, airspace volumes and significant points described
// by a JSON text.
export function readAirspace(text) {
  const document = parseJson(text);
  if (!document.succeeded) return document;

  const error = findDocumentError(document.value);
  if (error !== null) return { succeeded: false, error };

  return {
    succeeded: true,
    value: {
      aerodromes: document.value.aerodromes.map(toNamedPosition),
      volumes: document.value.airspace_volumes.map(toVolume),
      significantPoints:
        document.value.significant_points.map(toNamedPosition),
    },
  };
}

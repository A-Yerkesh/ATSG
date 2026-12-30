// Parses JSON texts and checks the kinds of values that several file formats
// have in common.

const NAME_PATTERN = /^[A-Z0-9-]{1,24}$/;

// Returns true if the value is a JSON object, not an array or null.
export function isObject(value) {
  return typeof value === "object" && value !== null && !Array.isArray(value);
}

// Returns true if the value is an identifier, e.g. "CTA-W-UPPER".
export function isName(value) {
  return typeof value === "string" && NAME_PATTERN.test(value);
}

// Returns the first problem in a list, or null if every item is valid.
export function findListError(items, itemKind, findItemError) {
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
export function findRepeatedName(items) {
  const names = new Set();
  for (const { name } of items) {
    if (names.has(name)) return name;
    names.add(name);
  }
  return null;
}

// Returns the value described by a JSON text.
export function parseJson(text) {
  try {
    return { succeeded: true, value: JSON.parse(text) };
  } catch (exception) {
    if (!(exception instanceof SyntaxError)) throw exception;
    return { succeeded: false, error: `not valid JSON: ${exception.message}` };
  }
}

// Compare decimal values, allowing equivalent spellings such as 0.042E3
// and 42. A rounded integer or underflow must not pass a schema by accident.
function decimal(literal: string) {
  const [mantissa, power = '0'] = literal.split(/[eE]/);
  const [whole, fraction = ''] = mantissa.replace(/^-/, '').split('.');
  const digits = (whole + fraction).replace(/^0+/, '');
  if (!digits) return '0';
  let end = digits.length;
  while (digits[end - 1] === '0') end--;
  const exponent = Number(power) - fraction.length + digits.length - end;
  return (literal.startsWith('-') ? '-' : '') + digits.slice(0, end) + 'e' + exponent;
}

function checkValue(key: string, value: unknown, context?: { source?: string }) {
  if (!key.isWellFormed() || (typeof value === 'string' && !value.isWellFormed()))
    throw new Error('Model returned invalid Unicode');
  if (typeof value !== 'number') return value;
  const source = context?.source;
  const serialized = String(value);
  if (
    !source ||
    !Number.isFinite(value) ||
    (source !== serialized && decimal(source) !== decimal(serialized))
  )
    throw new Error(
      'Model returned a number that cannot be preserved in JSON. Use strings for precise values.'
    );
  return value === 0 ? 0 : value;
}

export function parseModelOutput(content: string): Record<string, unknown> {
  let parsed: unknown;
  try {
    parsed = JSON.parse(content, checkValue);
  } catch (error) {
    if (error instanceof SyntaxError || error instanceof RangeError)
      throw new Error('Expected valid JSON from the model');
    throw error;
  }
  if (parsed && typeof parsed === 'object' && !Array.isArray(parsed))
    return parsed as Record<string, unknown>;
  throw new Error('Expected a JSON object from the model');
}

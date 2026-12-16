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

// JSON.parse keeps only the last value of a repeated key. In valid JSON each
// colon outside a string denotes one field, even when its key uses escapes.
function fieldCount(content: string) {
  let fields = 0;
  let quoted = false;
  for (let i = 0; i < content.length; i++) {
    const c = content[i];
    if (quoted && c === '\\') i++;
    else if (c === '"') quoted = !quoted;
    else if (!quoted && c === ':') fields++;
  }
  return fields;
}

export function parseModelOutput(
  content: string,
  kind: 'answer' | 'envelope' = 'answer'
): Record<string, unknown> {
  let parsed: unknown;
  let fields = 0;
  try {
    parsed = JSON.parse(content, (key, value, context?: { source?: string }) => {
      if (value && typeof value === 'object' && !Array.isArray(value)) fields += Object.keys(value).length;
      // Only answer values are stored and returned. Provider accounting and
      // timing fields can have more precision than JavaScript numbers.
      return kind === 'answer' ? checkValue(key, value, context) : value;
    });
  } catch (error) {
    if (error instanceof SyntaxError || error instanceof RangeError)
      throw new Error('Expected valid JSON from the model');
    throw error;
  }
  if (!parsed || typeof parsed !== 'object' || Array.isArray(parsed))
    throw new Error('Expected a JSON object from the model');
  if (fields !== fieldCount(content)) throw new Error('Model returned duplicate JSON fields');
  return parsed as Record<string, unknown>;
}

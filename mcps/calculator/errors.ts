const hints = {
  invalid_expression: 'Check the expression, argument counts and options for this operation.',
  needs_scientific: 'Use operation approximate for decimal digits or simplify for symbolic evaluation.',
  division_by_zero: 'Use a nonzero divisor.',
  irrational: 'Use operation approximate for decimal digits or simplify for a symbolic value.',
  domain: 'Check signs, function domains and denominators.',
  limit: 'Reduce the size or nesting of the expression.',
  units: 'Supply compatible fromUnit and toUnit values, such as km/h and m/s.',
  unsolved: 'Try simplifying the expression or specify the variable to solve for.',
  timeout: 'Split the calculation into smaller expressions.',
  busy: 'Retry after the pending calculations finish.',
  cancelled: 'Retry if the result is still needed.',
  engine: 'Try a smaller expression using supported functions.'
};

export type ErrorCode = keyof typeof hints;
export class CalculationError extends Error {
  readonly code: ErrorCode;
  constructor(message: string, code: ErrorCode = 'invalid_expression') {
    super(message);
    this.code = code;
  }
}

export function describeError(error: unknown) {
  const { code, message } =
    error instanceof CalculationError ? error : new CalculationError('Calculation failed', 'engine');
  return {
    code,
    message,
    hint: hints[code]
  };
}

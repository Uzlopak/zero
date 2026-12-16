const hints = {
  input: 'Check the expressions, types and required fields.',
  syntax: 'Check parentheses, declared names and operand types.',
  unsupported:
    'Use declarations and assertions for one query. The server runs the check and fetches the result.',
  limit: 'Reduce the number or size of the constraints.',
  cancelled: 'Retry if the result is still needed.',
  busy: 'Retry after pending checks finish.',
  engine: 'Try a smaller problem or restart the server.'
};
export type Code = keyof typeof hints;
export class LogicError extends Error {
  readonly code: Code;
  constructor(message: string, code: Code = 'input') {
    super(message);
    this.code = code;
  }
}
export function describe(error: unknown) {
  const { code, message } = error instanceof LogicError ? error : new LogicError('Solver failed', 'engine');
  return { code, message, hint: hints[code] };
}

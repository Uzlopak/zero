import { parentPort } from 'node:worker_threads';
import { compute } from './cortex.ts';
import { CalculationError } from './errors.ts';
import type { Request } from './evaluate.ts';

parentPort?.on('message', (input: Request) => {
  try {
    const answer = compute(input);
    if (answer.result.length > 8192) throw new CalculationError('Output length limit exceeded', 'limit');
    parentPort!.postMessage({ answer });
  } catch (error) {
    const failure =
      error instanceof CalculationError
        ? error
        : new CalculationError('Unable to evaluate this expression', 'engine');
    parentPort!.postMessage({ error: failure.message, code: failure.code });
  }
});

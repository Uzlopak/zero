import { parentPort } from 'node:worker_threads';
import { solve } from './solver.ts';
import { LogicError, describe } from './errors.ts';
import type { Request } from './types.ts';

parentPort?.on('message', async (input: Request) => {
  try {
    const answer = await solve(input);
    if (JSON.stringify(answer).length > 32768)
      throw new LogicError('Output exceeds 32768 characters', 'limit');
    parentPort!.postMessage({ answer });
  } catch (error) {
    const failure = describe(error);
    parentPort!.postMessage({ error: failure.message, code: failure.code });
  }
});

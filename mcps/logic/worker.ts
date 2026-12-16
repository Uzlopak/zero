import { Worker } from 'node:worker_threads';
import type { Request, Answer } from './types.ts';
import { LogicError, type Code } from './errors.ts';

type Job = {
  input: Request;
  timeout: number;
  resolve: (answer: Answer) => void;
  reject: (error: Error) => void;
  cleanup?: () => void;
};
type Response = { answer: Answer } | { error: string; code: Code };

// One shared worker keeps the engine warm across stateless MCP requests.
// Serialize calls so a cancellation or timeout only kills its own computation.
export class LogicWorker {
  private worker?: Worker;
  private active?: Job;
  private queue: Job[] = [];
  private timer?: NodeJS.Timeout;
  private graceMs: number;
  constructor(graceMs = 2500) {
    this.graceMs = graceMs;
  }

  run(input: Request, signal?: AbortSignal): Promise<Answer> {
    if (
      input.timeout_ms !== undefined &&
      (!Number.isInteger(input.timeout_ms) || input.timeout_ms < 1 || input.timeout_ms > 30000)
    )
      return Promise.reject(new LogicError('timeout_ms must be 1 to 30000'));
    if (this.queue.length >= 8) return Promise.reject(new LogicError('Solver is busy', 'busy'));
    return new Promise((resolve, reject) => {
      const job: Job = { input, timeout: (input.timeout_ms ?? 5000) + this.graceMs, resolve, reject };
      if (signal) {
        const cancel = () => {
          const error = new LogicError('Solve cancelled', 'cancelled');
          if (this.active === job) this.fail(error);
          else {
            this.queue = this.queue.filter((p) => p !== job);
            reject(error);
          }
        };
        if (signal.aborted) return cancel();
        signal.addEventListener('abort', cancel, { once: true });
        job.cleanup = () => signal.removeEventListener('abort', cancel);
      }
      this.queue.push(job);
      this.next();
    });
  }

  private next() {
    if (this.active) return;
    const job = this.queue.shift();
    if (!job) {
      this.worker?.unref();
      return;
    }
    this.active = job;
    try {
      if (!this.worker) {
        const worker = new Worker(new URL('./solver-worker.ts', import.meta.url), {
          execArgv: [],
          resourceLimits: { maxOldGenerationSizeMb: 192, stackSizeMb: 4 }
        });
        this.worker = worker;
        worker.on('message', (data: Response) => {
          if (worker !== this.worker || !this.active) return;
          if ('error' in data) this.active.reject(new LogicError(data.error, data.code));
          else this.active.resolve(data.answer);
          this.done();
        });
        const onFailure = () => {
          if (worker === this.worker) this.fail(new LogicError('Solver engine stopped', 'engine'));
        };
        worker.on('error', onFailure);
        worker.on('exit', onFailure);
      }
      this.worker.ref();
      this.timer = setTimeout(() => this.expired(), job.timeout);
      this.worker.postMessage(job.input);
    } catch {
      this.fail(new LogicError('Cannot start the solver engine', 'engine'));
    }
  }

  private expired() {
    void this.worker?.terminate();
    this.worker = undefined;
    this.active?.resolve({ status: 'unknown', verdict: 'unknown', reason: 'timeout' });
    this.done();
  }

  private done() {
    clearTimeout(this.timer);
    this.active?.cleanup?.();
    this.active = undefined;
    this.next();
  }

  private fail(error: LogicError) {
    void this.worker?.terminate();
    this.worker = undefined;
    this.active?.reject(error);
    this.done();
  }

  close() {
    const error = new LogicError('Solve cancelled', 'cancelled');
    for (const job of this.queue) {
      job.cleanup?.();
      job.reject(error);
    }
    this.queue = [];
    this.fail(error);
  }
}

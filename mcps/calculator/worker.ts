import { Worker } from 'node:worker_threads';
import type { Request, Answer } from './evaluate.ts';
import { CalculationError, type ErrorCode } from './errors.ts';

type Job = {
  input: Request;
  timeout: number;
  resolve: (answer: Answer) => void;
  reject: (error: Error) => void;
  cleanup?: () => void;
};
type Response = { answer: Answer } | { error: string; code: ErrorCode };

// One shared worker keeps the engine warm across stateless MCP requests.
// Serialize calls so a cancellation or timeout only kills its own computation.
export class CortexWorker {
  private worker?: Worker;
  private active?: Job;
  private queue: Job[] = [];
  private timer?: NodeJS.Timeout;
  private timeout: number;
  constructor(timeout = 8000) {
    this.timeout = timeout;
  }

  run(input: Request, timeout = this.timeout, signal?: AbortSignal): Promise<Answer> {
    if (this.queue.length >= 8) return Promise.reject(new CalculationError('Calculator is busy', 'busy'));
    return new Promise((resolve, reject) => {
      const job: Job = { input, timeout, resolve, reject };
      if (signal) {
        const cancel = () => {
          const error = new CalculationError('Calculation cancelled', 'cancelled');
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
        const worker = new Worker(new URL('./cortex-worker.ts', import.meta.url), {
          execArgv: [],
          resourceLimits: { maxOldGenerationSizeMb: 192, stackSizeMb: 4 }
        });
        this.worker = worker;
        worker.on('message', (data: Response) => {
          if (worker !== this.worker || !this.active) return;
          if ('error' in data) this.active.reject(new CalculationError(data.error, data.code));
          else this.active.resolve(data.answer);
          this.done();
        });
        const onFailure = () => {
          if (worker === this.worker) this.fail(new CalculationError('Math engine stopped', 'engine'));
        };
        worker.on('error', onFailure);
        worker.on('exit', onFailure);
      }
      this.worker.ref();
      this.timer = setTimeout(
        () => this.fail(new CalculationError('Calculation timed out', 'timeout')),
        job.timeout
      );
      this.worker.postMessage(job.input);
    } catch {
      this.fail(new CalculationError('Cannot start the math engine', 'engine'));
    }
  }

  private done() {
    clearTimeout(this.timer);
    this.active?.cleanup?.();
    this.active = undefined;
    this.next();
  }

  private fail(error: CalculationError) {
    void this.worker?.terminate();
    this.worker = undefined;
    this.active?.reject(error);
    this.done();
  }

  close() {
    const error = new CalculationError('Calculation cancelled', 'cancelled');
    for (const job of this.queue) {
      job.cleanup?.();
      job.reject(error);
    }
    this.queue = [];
    this.fail(error);
  }
}

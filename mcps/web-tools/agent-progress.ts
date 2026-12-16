export type Notify = (progress: number, message: string) => void | Promise<void>;
type Activity = 'searching' | 'query' | 'reading' | 'page' | 'source' | 'writing';
type Listener = (summary: string, milestone: boolean) => void;

// An agent_run wait lasts eight seconds, even when the job runs much longer.
const heartbeatMs = 3000;
const throttleMs = 1000;

function count(n: number, singular: string, plural = singular + 's') {
  return n + ' ' + (n === 1 ? singular : plural);
}

// Keep only local activity and counts. Queries, URLs, model text and provider
// errors must never be copied into notifications or retained by a listener.
export class AgentProgress {
  private id: string;
  private started = Date.now();
  private phase = 'Planning research';
  private searches = 0;
  private pages = 0;
  private sources = 0;
  private listeners = new Set<Listener>();

  constructor(id: string) {
    this.id = id;
  }
  private summary() {
    return [
      this.phase,
      count(this.searches, 'search', 'searches'),
      count(this.pages, 'page'),
      count(this.sources, 'source')
    ].join(', ');
  }

  update(event: Activity) {
    const previous = this.phase;
    switch (event) {
      case 'searching':
        this.phase = 'Searching the web';
        break;
      case 'reading':
        this.phase = 'Reading pages';
        break;
      case 'writing':
        this.phase = 'Writing report';
        break;
      case 'query':
        this.searches++;
        break;
      case 'page':
        this.pages++;
        break;
      case 'source':
        this.sources++;
        break;
      default:
        return;
    }
    if (!this.listeners.size) return;
    const message = this.summary();
    for (const listener of this.listeners) listener(message, previous !== this.phase);
  }

  watch(notify: Notify, signal: AbortSignal, created: boolean) {
    let next = 0;
    let closed = false;
    let busy = false;
    let queued: string | undefined;
    let idle: NodeJS.Timeout | undefined;
    let trailing: NodeJS.Timeout | undefined;
    let pending: string | undefined;
    let last = -Infinity;

    // A slow transport gets at most one outstanding send and the latest
    // pending update. It cannot delay the result or another caller.
    const send = (message: string) => {
      if (closed || signal.aborted) return;
      if (busy) {
        queued = message;
        return;
      }
      try {
        const sent = notify(next++, message.slice(0, 200));
        if (!sent) return;
        busy = true;
        void sent.then(() => {
          busy = false;
          const latest = queued;
          queued = undefined;
          if (latest) send(latest);
        }, close);
      } catch {
        close();
      }
    };
    const close = () => {
      closed = true;
      queued = undefined;
      this.listeners.delete(listener);
      clearTimeout(idle);
      clearTimeout(trailing);
    };
    const heartbeat = () => {
      if (closed || signal.aborted) return;
      const elapsed = Math.max(0, Math.floor((Date.now() - this.started) / 1000));
      idle = setTimeout(heartbeat, heartbeatMs);
      send('Still working (elapsed ' + elapsed + 's). ' + this.summary());
    };
    const flush = () => {
      clearTimeout(trailing);
      trailing = undefined;
      if (!pending) return;
      last = Date.now();
      const message = pending;
      pending = undefined;
      send(message);
    };
    const listener: Listener = (summary, milestone) => {
      clearTimeout(idle);
      idle = setTimeout(heartbeat, heartbeatMs);
      if (milestone) {
        flush();
        send(summary);
        return;
      }
      pending = summary;
      const remaining = last + throttleMs - Date.now();
      if (remaining <= 0) flush();
      else trailing ??= setTimeout(flush, remaining);
    };
    this.listeners.add(listener);
    const action = created ? 'Research started. Resume with runId ' : 'Research resumed for runId ';
    listener(action + this.id + '. ' + this.summary(), true);
    return () => {
      if (!closed && !signal.aborted) flush();
      close();
    };
  }
}

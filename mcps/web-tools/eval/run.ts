import { parseModelOutput } from '../model-output.ts';
import { answer, instruction, type Driver, type Message } from './model.ts';
import type { Task, Trial, Tool, Call } from './types.ts';
import type { Tools } from './tools.ts';
export type { Driver } from './model.ts';

function inputFor(name: Tool, raw: unknown) {
  if (typeof raw !== 'string' || raw.length > 16384) return '';
  try {
    const args = parseModelOutput(raw);
    if (
      name === 'web_search' &&
      typeof args.query === 'string' &&
      args.query.trim().length <= 2000 &&
      Object.keys(args).every((k) => k === 'query' || k === 'numResults')
    )
      return args.query.trim();
    if (
      name === 'web_fetch' &&
      Array.isArray(args.urls) &&
      args.urls.length === 1 &&
      typeof args.urls[0] === 'string' &&
      Object.keys(args).every((k) => k === 'urls' || k === 'maxCharacters')
    )
      return args.urls[0];
  } catch {
    /* An invalid call costs a turn but the agent can correct it. */
  }
  return '';
}

export async function execute(
  task: Task,
  tools: Tools,
  signal: AbortSignal,
  driver?: Driver,
  date?: string
): Promise<Trial> {
  const start = performance.now();
  const run: Trial = { task, calls: [], claims: [], ms: 0, turns: 0 };
  const known = new Set<string>();
  let sources = 0;
  let fault = driver && task.fault;
  async function invoke(name: Tool, input: string) {
    signal.throwIfAborted();
    const before = performance.now();
    const call: Call = { name, input, ms: 0 };
    run.calls.push(call);
    try {
      if (!input) call.error = 'invalid arguments';
      else if (name === 'web_fetch' && !known.has(input)) call.error = 'unlisted URL';
      else if (fault === name) {
        fault = undefined;
        call.error = 'injected';
      } else Object.assign(call, await tools.invoke(name, input, signal));
      for (const row of call.results ?? []) known.add(row.url);
      if (call.page) {
        call.page.source = ++sources;
        return call.page;
      }
      if (call.results) return { results: call.results };
      return { error: call.error === 'injected' ? 'Temporary tool failure. Try again.' : call.error };
    } catch (error) {
      call.error = signal.aborted ? 'timeout' : 'tool error';
      throw error;
    } finally {
      call.ms = Math.round(performance.now() - before);
    }
  }
  try {
    signal.throwIfAborted();
    if (!driver) {
      await invoke('web_search', task.query);
      const first = run.calls[0];
      if (!first.results) run.error = run.calls[0].error;
      for (const hit of first.results?.slice(0, 3) ?? []) await invoke('web_fetch', hit.url);
      return run;
    }
    const messages: Message[] = [
      { role: 'system', content: instruction + (date ? ' Evaluation date ' + date + '.' : '') },
      { role: 'user', content: task.prompt }
    ];
    for (;;) {
      signal.throwIfAborted();
      run.turns++;
      const message = await driver(messages, signal);
      signal.throwIfAborted();
      const calls = message.tool_calls;
      if (message.role !== 'assistant') {
        run.error = 'invalid model response';
        break;
      }
      if (calls == null || (Array.isArray(calls) && !calls.length)) {
        try {
          run.claims = answer(message.content);
          if (!run.claims.length) run.error = 'no evidence';
        } catch {
          run.error = 'invalid answer';
        }
        break;
      }
      if (run.calls.length >= 8) {
        run.error = 'call limit';
        break;
      }
      const call = Array.isArray(calls) && calls.length === 1 ? calls[0] : undefined;
      const name = call?.function?.name;
      if (
        (name !== 'web_search' && name !== 'web_fetch') ||
        typeof call.id !== 'string' ||
        !call.id ||
        call.type !== 'function'
      ) {
        run.error = 'invalid tool call';
        break;
      }
      const result = await invoke(name, inputFor(name, call.function.arguments));
      messages.push(
        { role: 'assistant', content: '', tool_calls: [call] },
        { role: 'tool', tool_call_id: call.id, content: JSON.stringify(result) }
      );
    }
  } catch {
    run.error = signal.aborted
      ? 'timeout'
      : run.calls.at(-1)?.error === 'tool error'
        ? 'tool failure'
        : 'provider failure';
  } finally {
    run.ms = Math.round(performance.now() - start);
  }
  return run;
}

import { parseArgs } from 'node:util';
import { mkdirSync, writeFileSync, unlinkSync } from 'node:fs';
import { dirname, join } from 'node:path';
import { toolSettings } from '../service.ts';
import { validDate } from '../search-options.ts';
import { tasks } from './tasks.ts';
import { execute } from './run.ts';
import { instruction, zero } from './model.ts';
import { openTools } from './tools.ts';
import { examples, fixture } from './fixture.ts';
import { compare, digest, report, save } from './report.ts';
import type { Run } from './types.ts';

const usage = `npm run eval -- list
npm run eval -- smoke [--out DIR]
npm run eval -- search|agent [--task ID | --group NAME] [--date YYYY-MM-DD] [--out DIR] [--label NAME]
npm run eval -- report DIR [--baseline DIR]`;

async function main() {
  const { values, positionals } = parseArgs({
    allowPositionals: true,
    options: {
      task: { type: 'string' },
      group: { type: 'string' },
      out: { type: 'string' },
      label: { type: 'string' },
      baseline: { type: 'string' },
      date: { type: 'string' },
      help: { type: 'boolean' }
    }
  });
  const [mode, dir] = positionals;
  if (!mode || values.help) return console.log(usage);
  if (mode === 'report' && dir && positionals.length === 2) {
    const current = report(dir);
    const delta = values.baseline ? compare(report(values.baseline), current) : undefined;
    console.log(JSON.stringify({ ...current, delta }, null, 2));
    return;
  }
  if (positionals.length !== 1 || values.baseline !== undefined || (values.task && values.group))
    throw new Error(usage);
  if (mode === 'list') {
    for (const t of tasks) console.log([t.group, t.id, t.prompt].join('\t'));
    return;
  }
  if (mode !== 'search' && mode !== 'agent' && mode !== 'smoke') throw new Error(usage);
  const started = new Date().toISOString();
  const date = values.date ?? started.slice(0, 10);
  if (!validDate(date)) throw new Error('Invalid evaluation date');
  const source = mode === 'smoke' ? examples : tasks;
  const selected = source.filter(
    (t) =>
      (values.task === undefined || values.task === t.id) &&
      (values.group === undefined || values.group === t.group)
  );
  if (!selected.length) throw new Error('Unknown task or group. Use the list command.');
  using local = mode === 'smoke' ? await fixture() : undefined;
  const env = process.env;
  const config =
    local ??
    toolSettings({
      SEARXNG_URL: env.SEARXNG_URL,
      ...(mode === 'agent' && {
        MODEL_URL: env.MODEL_URL,
        MODEL_NAME: env.MODEL_NAME,
        MODEL_KEY: env.MODEL_KEY
      })
    });
  if (!config.endpoint) throw new Error('Set SEARXNG_URL for live search');
  if (mode === 'agent' && !config.model) throw new Error('Set MODEL_URL for live agent evaluation');
  const output = values.out ?? join('eval-results', mode + '-' + started.replaceAll(':', '-'));
  mkdirSync(dirname(output), { recursive: true, mode: 0o700 });
  mkdirSync(output, { mode: 0o700 });
  await using tools = await openTools(config.endpoint, local?.read);
  const driver = config.model ? zero(config.model, tools) : undefined;
  const run: Run = {
    version: 1,
    mode,
    started,
    date,
    label: values.label ?? mode,
    model: config.model?.name,
    node: process.version,
    suite: digest(JSON.stringify([1, source, instruction, tools.definitions])),
    trials: []
  };
  const partial = join(output, 'partial.json');
  for (const task of selected) {
    const trial = await execute(task, tools, AbortSignal.timeout(120000), driver, date);
    run.trials.push(trial);
    writeFileSync(partial, JSON.stringify(run), { mode: 0o600 });
    console.error(
      `[${run.trials.length}/${selected.length}] ${task.id}  ${trial.error ?? 'finished'}  ${trial.calls.length} calls  ${trial.ms} ms`
    );
  }
  save(output, run);
  unlinkSync(partial);
  const { metrics } = report(output);
  console.log(JSON.stringify({ mode, output, metrics }, null, 2));
  if ((mode === 'smoke' && metrics.evidencePass !== 1) || metrics.errors === selected.length)
    process.exitCode = 1;
}
main().catch((error: Error) => {
  console.error(error.message);
  process.exitCode = 1;
});

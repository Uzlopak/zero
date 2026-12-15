// Only the Prometheus series emitted by Zero. Histograms expose their sums
// and counts separately, so the dashboard doesn't need to estimate quantiles.
export function parseMetrics(text) {
  const values = Object.create(null);
  for (const line of text.split('\n')) {
    const sample = /^zero_(\w+)(?:\{(.*)\})? (\S+)$/.exec(line);
    if (!sample) continue;
    const [, key, tags, raw] = sample;
    const number = Number(raw);
    if (!Number.isFinite(number) || key.endsWith('_bucket')) continue;
    const labels = Object.create(null);
    for (const [, name, value] of (tags ?? '').matchAll(/(\w+)="((?:[^"\\]|\\.)*)"/g)) {
      labels[name] = value.replace(/\\(.)/g, (_, c) => c === 'n' ? '\n' : c);
    }
    const group = labels.position ?? labels.engine ?? labels.finish_reason ?? labels.reason ?? labels.start;
    if (key === 'build_info') values.build = labels;
    else if (group !== undefined) (values[key] ??= Object.create(null))[group] = number;
    else values[key] = number;
  }
  if (!values.build?.model) throw new Error('Invalid server metrics');
  return values;
}

export function percent(part, total) {
  return total > 0 && Number.isFinite(part) ? part / total * 100 : null;
}

export function summary(m) {
  const count = m.time_to_first_token_seconds_count;
  return {
    finished: Object.values(m.requests_finished_total ?? {}).reduce((a, b) => a + b, 0),
    firstTokenMs: count ? m.time_to_first_token_seconds_sum * 1000 / count : null,
    hitRate: percent(m.prefix_cache_hit_tokens_total, m.prefix_cache_query_tokens_total),
    acceptance: percent(m.draft_tokens_accepted_total, m.draft_tokens_total),
    positions: Object.entries(m.draft_position_offered_total ?? {}).map(([position, offered]) => ({
      position, rate: percent(m.draft_position_accepted_total?.[position], offered)
    }))
  };
}

export function utilization(before, now) {
  const loads = [];
  for (const [engine, cycles] of Object.entries(now.gpu_cycles_total ?? {})) {
    const elapsed = cycles - before?.gpu_cycles_total?.[engine];
    const busy = now.gpu_busy_cycles_total?.[engine] - before?.gpu_busy_cycles_total?.[engine];
    if (elapsed > 0 && busy >= 0 && busy <= elapsed)
      loads.push({engine, load: percent(busy, elapsed)});
  }
  return loads;
}

// Compare like phases only. Processed prompt positions include the cached prefix.
export function liveRate(previous, slot, elapsedMs) {
  if (!slot.request_id || slot.request_id !== previous?.request_id ||
      previous.phase !== slot.phase || elapsedMs <= 0) return null;
  const count = s => s.phase === 'prompt' ? s.processed - s.cache : s.n_decoded;
  const delta = count(slot) - count(previous);
  return delta >= 0 && slot.phase !== 'loading' ? delta * 1000 / elapsedMs : null;
}

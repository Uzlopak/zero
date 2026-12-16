export function power(watts, joules, previous, seconds) {
  if (Number.isFinite(watts)) return watts;
  const delta = joules - previous;
  return seconds > 0 && delta >= 0 && Number.isFinite(delta) ? delta / seconds : null;
}

// Keep time in the monotonic clock domain. Each tab owns its samples and
// never interpolates over a hidden tab, a pause, or a failed scrape.
export function capture(rows, metrics, before, loads, time, slots = []) {
  const prior = before?.metrics;
  const seconds = (time - before?.sampleTime) / 1000;
  const load = loads.find(item => item.engine === 'ccs') ?? loads.find(item => item.engine === 'compute');
  rows.push({
    time, gap: !before, clock: metrics.gpu_clock_mhz, load: load?.load,
    active: slots.filter(s=>s.is_processing && s.request_id).map(s=>s.request_id),
    resident: metrics.experts_loaded, cacheLoads: metrics.expert_cache_loads_total,
    directPower: metrics.gpu_power_watts,
    memory: metrics.gpu_memory_resident_bytes / 2**30,
    available: metrics.memory_available_bytes / 2**30,
    gpuTemp: metrics.gpu_temperature_celsius,
    packageTemp: metrics.cpu_package_temperature_celsius,
    gpuPower: power(metrics.gpu_power_watts, metrics.gpu_energy_joules_total,
      prior?.gpu_energy_joules_total, seconds),
    packagePower: power(undefined, metrics.cpu_package_energy_joules_total,
      prior?.cpu_package_energy_joules_total, seconds),
    throttled: metrics.gpu_throttled === 1
  });
  while (rows.length > 1000 || rows[0].time < time - 900000) rows.shift();
}

export function recent(rows, minutes) {
  return rows.filter(row => row.time >= rows.at(-1).time - minutes * 60000);
}

export function percentiles(values) {
  const sorted = values.filter(Number.isFinite).sort((a,b) => a-b);
  return [50,90,99].map(p => sorted[Math.ceil(sorted.length * p / 100) - 1] ?? null);
}

export function latencyStats(rows) {
  const completed = rows.filter(r => r.finish_reason === 'stop' || r.finish_reason === 'length');
  const counts = Object.create(null);
  let intervals = 0;
  for (const row of completed) {
    for (const [bound,count] of Object.entries(row.itl_ms ?? {})) {
      counts[bound] = (counts[bound] ?? 0) + count;
      intervals += count;
    }
  }
  return {
    requests: completed.length,
    queue: percentiles(completed.map(r => r.queue_ms)),
    first: percentiles(completed.map(r => r.ttft_ms)),
    total: percentiles(completed.map(r => r.duration_ms)),
    bins: Object.entries(counts), intervals
  };
}

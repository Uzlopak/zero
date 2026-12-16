// The three endpoints are sampled independently. A completion supersedes a
// busy slot, and a busy slot supersedes a stale FIFO entry for the same ID.
export function requestRows(slots, queue, history) {
  const seen = new Set(history.map(r=>r.request_id));
  const live = [];
  for (const slot of slots) {
    if (!slot.is_processing || !slot.request_id || seen.has(slot.request_id)) continue;
    seen.add(slot.request_id);
    live.push({...slot,prompt_tokens:slot.total,cached_tokens:slot.cache,completion_tokens:slot.n_decoded});
  }
  for (const item of queue) {
    if (!seen.has(item.request_id)) live.push({...item,phase:'queued'});
  }
  return live.concat(history);
}

// wait_ms ends at slot acquisition. The first token stamp includes both
// admission and prompt evaluation, and can be absent on errors or aborts.
export function timeline({wait_ms:wait,queue_ms:queue,ttft_ms:first,duration_ms:total}) {
  const stages = [['Preparation',wait-queue],['Queue',queue]];
  if (first == null) stages.push(['After admission',total-wait]);
  else stages.push(['Slot to first token',first-wait],['After first token',total-first]);
  return stages.every(([,ms])=>Number.isFinite(ms) && ms>=0) ? stages : [];
}

function bounds(rows,key) {
  const values = rows.map(r=>r[key]).filter(Number.isFinite);
  return values.length ? [Math.min(...values),Math.max(...values)] : null;
}

// Join by the active slot IDs seen in each poll, independent of server/client
// clock skew. Interval readings need two consecutive polls of the same ID.
export function observations(samples,id) {
  const rows = [];
  let previous, loads = null;
  for (const sample of samples) {
    if (!sample.active.includes(id)) {
      previous = undefined;
      continue;
    }
    const continuous = previous && !sample.gap;
    const delta = sample.cacheLoads - previous?.cacheLoads;
    if (continuous && Number.isFinite(delta) && delta >= 0) loads = (loads ?? 0)+delta;
    rows.push(continuous ? sample : {...sample,load:null,gpuPower:sample.directPower});
    previous = sample;
  }
  return {
    count:rows.length, clock:bounds(rows,'clock'), load:bounds(rows,'load'),
    gpuTemp:bounds(rows,'gpuTemp'), gpuPower:bounds(rows,'gpuPower'),
    resident:bounds(rows,'resident'), loads
  };
}

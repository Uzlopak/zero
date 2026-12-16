import { updateGpu } from './gpu.mjs';
import { summary, utilization, liveRate } from './metrics.mjs';
import { histogramBar, plotHistory } from './chart.mjs';
import { verification } from './speculation.mjs';

import { get, set, fmt, pct, ms, title, node } from './display.mjs';
import { updateRequests } from './requests.mjs';

const memory = bytes => bytes == null ? '—' : fmt(bytes / 2**30)+' GiB';
function bar(label, value, max = 100) {
  const gauge = node('progress');
  gauge.setAttribute('aria-label', label);
  gauge.max = max;
  gauge.value = value;
  return gauge;
}
function pair(label, value) {
  const row = node('div', '', 'row');
  row.append(node('span', label),node('span', value));
  return row;
}

function hardware(m, loads) {
  const clock = m.gpu_clock_mhz;
  const reasons = Object.entries(m.gpu_throttle_reason ?? {}).filter(([,v])=>v).map(([k])=>k);
  const entries = [
    ['GPU clock', clock == null ? '—' : fmt(clock)+' MHz'],
    ['Clock limit', m.gpu_max_clock_mhz == null ? '—' : fmt(m.gpu_max_clock_mhz)+' MHz'],
    ['Throttling', m.gpu_throttled == null ? '—' : m.gpu_throttled ? reasons.join(', ') || 'Yes' : 'No'],
    ['GPU resident', memory(m.gpu_memory_resident_bytes)],
    ['Available memory', memory(m.memory_available_bytes)],
    ['System memory', memory(m.memory_total_bytes)]
  ];
  if (m.gpu_power_limit_watts != null) entries.push(['GPU power limit',fmt(m.gpu_power_limit_watts)+' W']);
  for (const {engine,load} of loads) entries.push([engine.toUpperCase()+' load',pct(load)]);
  get('hardware').replaceChildren(...entries.flatMap(([label,value])=>[node('dt',label),node('dd',value)]));
}

function activity(slots, queue, before) {
  const now = performance.now();
  const busy = slots.filter(s=>s.is_processing).length;
  set('active', busy+' of '+slots.length+' slots busy');
  get('slots').replaceChildren(...slots.map(s=>{
    const slot = node('div','','slot');
    const label = 'Slot '+s.id+' · '+title(s.phase);
    const used = fmt(s.context_used)+' / '+fmt(s.n_ctx)+' context';
    slot.append(pair(label,used),bar(label,s.context_used,s.n_ctx));
    const details = [fmt(s.cache)+' cached',fmt(s.n_decoded)+' generated'];
    if (s.phase === 'prompt') details.unshift(fmt(s.processed)+' / '+fmt(s.total)+' prompt tokens');
    const rate = liveRate(before?.slots?.find(previous=>previous.id === s.id),s,now - before?.sampleTime);
    if (rate != null) details.push(fmt(rate)+' tok/s live');
    if (s.request_id) details.unshift(s.request_id);
    else if (s.context_used) details.unshift('Last request');
    slot.append(node('small',details.join(' · ')));
    return slot;
  }));
  get('queue').replaceChildren(...queue.map(q=>pair('Queue #'+q.position+' · '+q.request_id,ms(q.queue_ms))));
}

export function renderIdentity(m) {
  set('model',m.build.model);
  get('expert-cache').hidden = m.experts_loaded == null && m.expert_cache_loads_total == null;
  set('experts-loaded',fmt(m.experts_loaded));
  set('cache-loads',fmt(m.expert_cache_loads_total));
  set('context',fmt(m.max_context_tokens)+' context'+(m.build.kv ? ' · '+m.build.kv.toUpperCase()+' KV' : ''));
  set('build',m.build.commit ? 'Build '+m.build.commit.slice(0,8) : '');
}

export function render(m, before, slots, queue, history, sampleTime) {
  const data = summary(m);
  set('finished',fmt(data.finished));
  set('running',fmt(m.requests_running)+' running · '+fmt(m.requests_waiting)+' queued');
  set('tokens',fmt(m.generation_tokens_total));
  set('prompt',fmt(m.prompt_tokens_total)+' prompt tokens read');
  set('ttft',ms(data.firstTokenMs));
  set('hit',pct(data.hitRate));
  set('cached',fmt(m.prefix_cache_hit_tokens_total)+' of '+fmt(m.prefix_cache_query_tokens_total)+' tokens');
  const draft = [m.build.draft !== 'none' && m.build.draft, Number(m.build.ngram) && 'n-gram'].filter(Boolean).join(' + ');
  const passes = verification(m);
  set('draft',draft.toUpperCase() || (m.draft_tokens_total || passes ? 'Active' : 'Off'));
  get('spec-details').hidden = !draft && !m.draft_tokens_total && !passes;
  set('tokens-per-pass',fmt(passes?.tokens));
  set('rounds',passes ? fmt(passes.rounds)+(passes.rounds === 1 ? ' verification pass' : ' verification passes') : 'Waiting for verified drafts');
  set('mtp-threshold',Number.isFinite(m.mtp_threshold) ? 'Last MTP threshold · '+pct(m.mtp_threshold*100) : '');
  const lengths = get('lengths');
  lengths.replaceChildren();
  if (!passes) lengths.textContent='No verification passes yet';
  passes?.lengths.forEach((count,i)=>{
    lengths.append(histogramBar(i,count,passes.rounds,
      i+(i === 1 ? ' draft' : ' drafts')+' accepted · '+fmt(count)+' of '+fmt(passes.rounds)+' passes'));
  });
  get('acceptance').replaceChildren(node('strong',pct(data.acceptance)),node('small',
    fmt(m.draft_tokens_accepted_total)+' of '+fmt(m.draft_tokens_total)+' draft tokens accepted'));
  get('positions').replaceChildren(...data.positions.map(({position,rate})=>{
    const label='Position '+position;
    const row=pair(label,pct(rate));
    row.firstChild.after(bar(label,rate));
    return row;
  }));
  const loads = utilization(before?.metrics,m);
  hardware(m,loads);
  updateGpu(m,before,loads,sampleTime,slots);
  activity(slots,queue,before);
  plotHistory(history);
  updateRequests(slots,queue,history);
}

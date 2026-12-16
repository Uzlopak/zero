import { percent } from './metrics.mjs';

// Each sequence that verified a draft offered position 1 once. Acceptance is a
// prefix, so subtract adjacent survival counts to recover exact lengths.
export function verification(metrics) {
  const offered = metrics.draft_position_offered_total ?? {};
  const accepted = metrics.draft_position_accepted_total ?? {};
  const rounds = offered[1];
  if (!Number.isInteger(rounds) || rounds <= 0) return null;
  const width = Object.keys(offered).length;
  let previous = rounds, hits = 0;
  const lengths = [];
  for (let i=1; i<=width; i++) {
    const count = accepted[i];
    if (!Number.isInteger(offered[i]) || !Number.isInteger(count) ||
        count < 0 || count > previous || count > offered[i]) return null;
    lengths.push(previous-count);
    previous = count;
    hits += count;
  }
  lengths.push(previous);
  return { rounds, tokens: 1 + hits / rounds, lengths };
}

export function draftPoint(row) {
  const rate = percent(row.draft_accepted, row.draft_tokens);
  if (rate == null || !row.draft_rounds) return null;
  return { rate, tokens: 1 + row.draft_accepted / row.draft_rounds };
}

// The selector uses actual server bucket edges. Counts are disjoint, and the
// upper bound is inclusive, so only later buckets contribute to a stall.
export function stallStats(rows, threshold, successfulOnly = true) {
  let count = 0, affected = 0, intervals = 0, last = null, max = null;
  for (const row of rows) {
    if (successfulOnly && row.finish_reason !== 'stop' && row.finish_reason !== 'length') continue;
    const before = count;
    for (const [bound,n] of Object.entries(row.itl_ms ?? {})) {
      intervals += n;
      if (bound === '+Inf' || Number(bound) > threshold) count += n;
    }
    if (count > before) affected++;
    if (Number.isFinite(row.last_gap_ms)) last = row.last_gap_ms;
    if (Number.isFinite(row.max_gap_ms)) max = Math.max(max ?? 0,row.max_gap_ms);
  }
  return {count,affected,intervals,last,max};
}

const fmt = new Intl.NumberFormat(undefined,{maximumFractionDigits:2}).format;
const byId = id => document.getElementById(id);
const gapText = ms => ms == null ? '—' : ms < 1000 ? fmt(ms)+' ms' : fmt(ms/1000)+' s';

export function renderStalls(rows, range) {
  const cutoff = byId('stall-cutoff');
  const update = () => {
    const {count,affected,intervals,last,max} = stallStats(rows, Number(cutoff.value));
    byId('stall-count').textContent = intervals ? fmt(count) : '—';
    byId('stall-summary').textContent = intervals ?
      'of '+fmt(intervals)+' gaps · '+affected+(affected === 1 ? ' reply' : ' replies')+' affected' :
      'Waiting for token intervals';
    byId('stall-last').textContent = gapText(last);
    byId('stall-max').textContent = gapText(max);
    byId('stall-range').textContent = 'Server token gaps · Successful replies in last '+range;
  };
  cutoff.onchange = update;
  update();
}

let inspected;
export function renderDraftHistory(rows, range) {
  const graph = byId('draft-trend');
  const points = rows.map(draftPoint);
  const detail = byId('draft-detail');
  const time = byId('draft-time');
  byId('draft-range').textContent = 'Last '+range+' requests · Oldest to newest';
  graph.replaceChildren();
  graph.hidden = !points.some(Boolean);
  if (graph.hidden) {
    inspected = undefined;
    time.textContent = 'No verified drafts in this range';
    detail.textContent = '';
    return;
  }
  for (const point of points) {
    const column = document.createElement('span');
    column.setAttribute('aria-hidden','true');
    if (point) {
      const bar = document.createElement('i');
      bar.style.height = point.rate+'%';
      column.append(bar);
    }
    graph.append(column);
  }
  const end = rows.length-1;
  graph.setAttribute('aria-valuemax',end);
  function select(index) {
    const row = rows[index];
    const point = points[index];
    inspected = index === end ? undefined : row.request_id;
    graph.querySelector('.selected')?.classList.remove('selected');
    graph.children[index].classList.add('selected');
    time.textContent = (index === end ? 'Latest' : 'Request '+(index+1))+' · '+new Date(row.finished_ms).toLocaleTimeString();
    const parts = point ? [fmt(point.rate)+'% accepted',fmt(row.draft_accepted)+' of '+fmt(row.draft_tokens)+' drafts',
      fmt(point.tokens)+' tokens/pass'] : ['No verified drafts'];
    if (Number.isFinite(row.mtp_threshold)) parts.push('MTP threshold '+fmt(row.mtp_threshold*100)+'%');
    detail.textContent = parts.join(' · ');
    graph.setAttribute('aria-valuenow',index);
    graph.setAttribute('aria-valuetext',time.textContent+' · '+detail.textContent);
  }
  const prior = rows.findIndex(row=>row.request_id === inspected);
  select(prior < 0 ? end : prior);
  graph.onpointermove = event => {
    const rect = graph.getBoundingClientRect();
    const index = Math.floor((event.clientX - rect.left) / rect.width * rows.length);
    select(Math.min(end,Math.max(0,index)));
  };
  graph.onpointerleave = graph.onblur = () => select(end);
  graph.onkeydown = event => {
    const index = Number(graph.getAttribute('aria-valuenow'));
    const next = {Home:0,End:end,ArrowLeft:index-1,ArrowRight:index+1}[event.key];
    if (!Number.isInteger(next)) return;
    event.preventDefault();
    select(Math.min(end,Math.max(0,next)));
  };
}

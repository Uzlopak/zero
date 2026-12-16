import { get, set, fmt, pct, ms, title, node, stateTag } from './display.mjs';
import { percent } from './metrics.mjs';
import { drawIntervals } from './chart.mjs';
import { draftPoint, stallStats } from './speculation.mjs';
import { timeline } from './request-data.mjs';
import { requestHardware } from './gpu.mjs';

const dialog = get('inspector');
const cutoff = get('request-cutoff');
const rate = value => value > 0 ? fmt(value)+' tok/s' : '—';
let selected;

function details(id, items) {
  get(id).replaceChildren(...items.flatMap(([label,value])=>[node('dt',label),node('dd',value)]));
}

function execution(row) {
  set('request-end',new Date(row.finished_ms).toLocaleString());
  const bar = get('request-bar');
  const phases = get('request-phases');
  bar.replaceChildren();
  phases.replaceChildren();
  for (const [label,duration] of timeline(row)) {
    const segment = node('span');
    segment.style.flexGrow = duration;
    bar.append(segment);
    const item = node('div');
    item.append(node('span',label),node('strong',ms(duration)));
    phases.append(item);
  }
  bar.hidden = !bar.childElementCount || !row.duration_ms;
  get('request-total').replaceChildren(node('span','First token · '+ms(row.ttft_ms)),
    node('strong','Total · '+ms(row.duration_ms)));
}

function live(row) {
  const queued = row.phase === 'queued';
  set('live-phase',queued ? 'Queue position '+row.position : 'Slot '+row.id+' · '+fmt(row.processed)+' / '+fmt(row.total)+' prompt tokens');
  const progress = get('live-progress');
  progress.hidden = queued || !row.total;
  progress.max = row.total || 1;
  progress.value = row.processed ?? 0;
  set('live-detail',queued ? ms(row.queue_ms)+' in queue' :
    fmt(row.context_used)+' / '+fmt(row.n_ctx)+' context'+(row.cache_start?' · '+title(row.cache_start)+' cache':''));
}

function gaps(row) {
  const bins = Object.entries(row.itl_ms ?? {});
  const {intervals,last,max} = stallStats([row],Number(cutoff.value),false);
  drawIntervals(get('request-distribution'),bins,intervals,'No token intervals');
  get('gap-summary').hidden = cutoff.hidden = !intervals;
  set('request-last',ms(last));
  set('request-max',ms(max));
  cutoff.onchange = () => set('request-stalls',fmt(stallStats([row],Number(cutoff.value),false).count));
  cutoff.onchange();
}

function hardware(id) {
  const data = requestHardware(id);
  const range = (pair,unit='') => !pair ? '—' :
    (pair[0] === pair[1] ? fmt(pair[0]) : fmt(pair[0])+'–'+fmt(pair[1]))+unit;
  set('request-samples',data.count ? fmt(data.count)+(data.count===1?' sample':' samples') : '');
  const items = [];
  if (data.count) {
    items.push(['GPU clock',range(data.clock,' MHz')],['Compute load',range(data.load,'%')],
      ['GPU temperature',range(data.gpuTemp,' °C')],['GPU power',range(data.gpuPower,' W')]);
    if (data.resident || data.loads != null)
      items.push(['Loaded experts',range(data.resident)],['Observed cache loads',fmt(data.loads)]);
  }
  details('request-device',items);
  set('request-source',data.count ?
    'Server-wide readings from polls with this request active. Other slots can contribute.' :
    'No hardware samples for this request in this tab.');
}

function render(row) {
  selected = row;
  set('request-id',row.request_id);
  get('request-state').replaceChildren(stateTag(row));
  const pending = !!row.phase;
  get('request-live').hidden = !pending;
  for (const id of ['execution','request-gaps','request-spec']) get(id).hidden = pending;
  dialog.querySelector('.request-columns').hidden = row.phase === 'queued' || row.phase === 'loading';
  if (pending) live(row);
  else {
    execution(row);
    gaps(row);
    const draft = draftPoint(row);
    if (draft) details('request-draft',[
      ['Accepted',fmt(row.draft_accepted)+' of '+fmt(row.draft_tokens)+' · '+pct(draft.rate)],
      ['Tokens per pass',fmt(draft.tokens)],['Verification passes',fmt(row.draft_rounds)],
      ['MTP threshold',row.mtp_threshold == null ? '—' : pct(row.mtp_threshold*100)]]);
    else get('request-draft').replaceChildren(node('small','No verified drafts'));
  }
  const cached = row.cached_tokens;
  details('request-cache',[
    ['Prompt tokens',fmt(row.prompt_tokens)],['Reused',fmt(cached)+' · '+pct(percent(cached,row.prompt_tokens))],
    [pending?'Uncached':'Evaluated',fmt(row.prompt_tokens-cached)]]);
  details('request-generation',[
    ['Output tokens',fmt(row.completion_tokens)],['Prefill',rate(row.prefill_tps)],['Decode',rate(row.decode_tps)]]);
  hardware(row.request_id);
}

export function inspect(row) {
  cutoff.replaceChildren(...Array.from(get('stall-cutoff').options,o=>o.cloneNode(true)));
  cutoff.value = get('stall-cutoff').value;
  render(row);
  dialog.showModal();
  dialog.scrollTop = 0;
}

export function follow(rows) {
  if (!dialog.open || !selected?.phase) return;
  const row = rows.find(r=>r.request_id === selected.request_id);
  if (row) render(row);
  else set('live-detail','Last observation · No longer in the live list');
}

get('close-inspector').onclick = () => dialog.close();
dialog.onclose = () => {
  const button = [...get('history').querySelectorAll('button')].find(el=>el.textContent === selected?.request_id);
  (button ?? get('search')).focus({preventScroll:true});
  selected = null;
};

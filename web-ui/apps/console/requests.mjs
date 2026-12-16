import { get, set, node, fmt, ms, stateTag } from './display.mjs';
import { requestRows } from './request-data.mjs';
import { inspect, follow } from './inspector.mjs';

let rows = [];
let page = 0;
const search = get('search');
const outcome = get('outcome');
const body = get('history');

function rowElement(r) {
  const tr = node('tr');
  const cell = node('td');
  const button = node('button',r.request_id);
  button.setAttribute('aria-label','Inspect '+r.request_id);
  button.setAttribute('aria-haspopup','dialog');
  cell.append(button);
  tr.onclick = () => inspect(r);
  const tag = node('td');
  tag.append(stateTag(r));
  const time = node('td','Live');
  if (r.finished_ms != null) {
    const date = new Date(r.finished_ms);
    time.textContent = date.toLocaleTimeString();
    time.title = date.toLocaleString();
  }
  const prompt = r.phase === 'prompt' ? fmt(r.processed)+' / '+fmt(r.total) : fmt(r.prompt_tokens);
  tr.append(time,cell,tag,...[prompt,fmt(r.cached_tokens),fmt(r.completion_tokens),
    fmt(r.prefill_tps || null),fmt(r.decode_tps || null),ms(r.queue_ms),ms(r.ttft_ms),ms(r.duration_ms)]
    .map(v=>node('td',v)));
  return tr;
}

function table() {
  const term = search.value.toLowerCase().trim();
  const state = outcome.value;
  const matches = rows.filter(r=>r.request_id.toLowerCase().includes(term) &&
    (!state || (state === 'live' ? r.phase : state === (r.finish_reason ?? r.phase))));
  page = Math.max(0,Math.min(page,Math.ceil(matches.length/10)-1));
  const start = page * 10;
  const focused = body.contains(document.activeElement) && document.activeElement.textContent;
  body.replaceChildren(...matches.slice(start,start+10).map(rowElement));
  if (focused) {
    const button = [...body.querySelectorAll('button')].find(el=>el.textContent === focused);
    (button ?? search).focus({preventScroll:true});
  }
  get('prev').disabled = page === 0;
  get('next').disabled = start + 10 >= matches.length;
  set('matches', matches.length ? (start+1)+'–'+Math.min(start+10,matches.length)+' of '+matches.length :
    rows.length ? 'No matching requests' : 'No requests yet');
}
search.oninput = outcome.onchange = () => { page = 0; table(); };
get('prev').onclick = () => { page--; table(); };
get('next').onclick = () => { page++; table(); };

export function updateRequests(slots,queue,history) {
  const next = requestRows(slots,queue,history);
  if (!rows[0]?.phase && !next[0]?.phase && rows.length === next.length &&
      rows[0]?.request_id === next[0]?.request_id && rows[0]?.finished_ms === next[0]?.finished_ms) return;
  rows = next;
  table();
  follow(rows);
}
table();

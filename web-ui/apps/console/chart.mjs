import { latencyStats } from './history.mjs';
import { renderDraftHistory, renderStalls } from './speculation.mjs';
const plots = document.querySelector('#plots');
const range = document.querySelector('#range');
const point = document.querySelector('#point');
const duration = document.querySelector('#duration');
const format = new Intl.NumberFormat(undefined, { maximumFractionDigits: 2 });
const rate = value => value > 0 ? format.format(value) : '—';
const svg = (tag, attrs) => {
  const node = document.createElementNS('http://www.w3.org/2000/svg', tag);
  for (const [key, value] of Object.entries(attrs)) node.setAttribute(key, value);
  return node;
};

function plot(id, rows) {
  const panel = document.getElementById(id);
  const chart = panel.querySelector('.chart');
  const label = panel.querySelector('strong');
  const width = chart.clientWidth;
  const height = chart.clientHeight;
  const values = rows.map(row => row[id + '_tps']);
  const max = Math.max(1, ...values) * 1.08;
  const x = i => values.length > 1 ? i / (values.length - 1) * width : width / 2;
  const y = i => height * (1 - values[i] / max);
  const graph = svg('svg', { 'aria-hidden': 'true' });
  for (let i = 0; i <= 3; i++)
    graph.append(svg('line', {class:'rule', x1:0, x2:width, y1:height*i/3, y2:height*i/3}));
  const gradient = svg('linearGradient', { id: id+'-fill', x1:0, x2:0, y1:0, y2:1 });
  for (const [offset, opacity] of [[0, .21], [1, .01]])
    gradient.append(svg('stop', { offset, 'stop-color':'var(--series)', 'stop-opacity':opacity }));
  graph.append(gradient);
  // A single output token has no decode step. Leave a gap for missing rates.
  let start = 0;
  for (let i = 0; i <= values.length; i++) {
    if (values[i] > 0) continue;
    if (i - start === 1) graph.append(svg('circle', {cx:x(start),cy:y(start),r:2.5,fill:'var(--series)'}));
    if (i - start > 1) {
      const points = values.slice(start, i).map((_, j) => x(start+j)+','+y(start+j)).join(' ');
      graph.append(svg('polygon', {points:x(start)+','+height+' '+points+' '+x(i-1)+','+height,
        fill:'url(#'+id+'-fill)', stroke:'none'}), svg('polyline',{points, 'stroke-width':2.2}));
    }
    start = i + 1;
  }
  const dot = svg('circle', {class:'marker',r:4.5});
  graph.append(dot);
  chart.replaceChildren(graph);
  if (!values.some(v=>v>0)) {
    const hint = document.createElement('span');
    hint.className = 'empty';
    hint.textContent = rows.length ? 'No measured rate' : 'Waiting for requests';
    chart.append(hint);
  }
  return index => {
    label.textContent = rate(values[index]);
    dot.style.display = values[index] > 0 ? '' : 'none';
    if (values[index] > 0) {
      dot.setAttribute('cx', x(index));
      dot.setAttribute('cy', y(index));
    }
  };
}

export function histogramBar(labelText, count, total, title) {
  const share = count / total * 100;
  const bin = document.createElement('div');
  const bar = document.createElement('i');
  const label = document.createElement('span');
  bin.title = title;
  bin.setAttribute('role','listitem');
  bin.setAttribute('aria-label',title);
  label.textContent = labelText;
  bar.style.height = (share * 0.65)+'%';
  if (count) bar.style.minHeight = '2px';
  bin.append(share > 0 && share < 1 ? '<1%' : Math.round(share)+'%',bar,label);
  return bin;
}

function drawLatency(rows) {
  const { requests, queue, first, total, bins, intervals } = latencyStats(rows);
  document.getElementById('request-count').textContent = requests+' successful · Last '+range.value;
  document.getElementById('interval-count').textContent = format.format(intervals)+(intervals === 1 ? ' interval' : ' intervals');
  const table = document.querySelector('#latency tbody');
  table.replaceChildren();
  for (const [label,values] of [['Queue wait',queue],['First token',first],['End to end',total]]) {
    const row = table.insertRow();
    row.insertCell().textContent = label;
    for (const ms of values) {
      row.insertCell().textContent = ms == null ? '—' :
        ms >= 1000 ? format.format(ms/1000)+' s' : format.format(ms)+' ms';
    }
  }
  drawIntervals(document.getElementById('distribution'),bins,intervals,'Waiting for a reply with at least two tokens');
}

export function drawIntervals(graph,bins,intervals,empty) {
  graph.replaceChildren();
  if (!intervals) {
    graph.textContent = empty;
    return;
  }
  for (const [index,[bound,count]] of bins.entries()) {
    const previous = bins[index-1]?.[0];
    const interval = bound === '+Inf' ? 'Over '+previous : previous ? 'Over '+previous+' to '+bound : 'Up to '+bound;
    graph.append(histogramBar(bound === '+Inf' ? '>'+previous : bound,count,intervals,
      interval+' ms · '+format.format(count)+' of '+format.format(intervals)+' intervals'));
  }
}

let history = [];
let selected;
function draw() {
  const rows = history.slice(0, Number(range.value)).reverse();
  drawLatency(rows);
  renderStalls(rows,range.value);
  renderDraftHistory(rows,range.value);
  const views = ['prefill','decode'].map(id => plot(id,rows));
  const select = index => {
    const row = rows[index];
    selected = index === rows.length - 1 ? undefined : row?.request_id;
    for (const render of views) render(index);
    point.textContent = row ? (selected ? 'Request ' + (index + 1) : 'Latest') + ' · ' +
      new Date(row.finished_ms).toLocaleTimeString() + ' · ' + row.completion_tokens + ' output tokens'
      : 'No completed requests';
    duration.textContent = row ? format.format(row.duration_ms) + ' ms total' : '';
  };
  const index = rows.findIndex(row=>row.request_id === selected);
  select(index === -1 ? rows.length - 1 : index);
  for (const chart of plots.querySelectorAll('.chart')) {
    chart.onpointermove = event => {
      const bounds = chart.getBoundingClientRect();
      const position = Math.min(1,Math.max(0,(event.clientX - bounds.left) / bounds.width));
      select(Math.round(position * (rows.length-1)));
    };
    chart.onpointerleave = () => select(rows.length - 1);
  }
}

range.onchange = draw;
new ResizeObserver(draw).observe(plots);
export function plotHistory(rows) {
  if (rows[0]?.request_id === history[0]?.request_id && rows.length === history.length) return;
  history = rows;
  draw();
}

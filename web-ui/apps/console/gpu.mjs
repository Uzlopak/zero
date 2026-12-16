import { capture, recent } from './history.mjs';
import { observations } from './request-data.mjs';

const root = document.querySelector('#gpu-plots');
const range = document.querySelector('#gpu-range');
const stamp = document.querySelector('#sample-time');
const samples = [];
const formatter = new Intl.NumberFormat(undefined, { maximumFractionDigits: 2 });
const valueText = (value, units) => Number.isFinite(value) ? formatter.format(value)+' '+units : '—';
const localTime = row => new Date(performance.timeOrigin + row.time).toLocaleTimeString();
const items = [
  ['clock', 'GPU clock', 'MHz'], ['load', 'Compute load', '%'],
  ['memory', 'GPU resident', 'GiB'], ['available', 'Available memory', 'GiB'],
  ['gpuPower', 'GPU power', 'W'], ['gpuTemp', 'GPU temperature', '°C'],
  ['packagePower', 'CPU package power', 'W'], ['packageTemp', 'CPU package temp.', '°C']
];
let visible = [];
let focused;

function element(tag, parent, text = '') {
  const node = document.createElement(tag);
  node.textContent = text;
  parent.append(node);
  return node;
}

const plots = items.map(([id, name, units]) => {
  const panel = element('div',root);
  panel.id = id;
  element('h3', panel, name);
  const number = element('strong',panel);
  const trace = element('div',panel);
  trace.className = 'trace';
  trace.tabIndex = 0;
  trace.setAttribute('role','slider');
  trace.setAttribute('aria-label',name+' history');
  trace.setAttribute('aria-valuemin','0');
  // Only static markup. Sample values enter the SVG through numeric attributes.
  trace.innerHTML = '<svg aria-hidden="true" viewBox="0 0 240 72" preserveAspectRatio="none">' +
    '<path class="rule" d="M0 5H240 M0 36H240 M0 67H240"/><path class="throttle"/>' +
    '<path class="series"/><path class="guide"/><circle class="marker" r="3.5"/></svg>';
  const hint = element('span',trace);
  const bounds = element('small',panel);
  trace.onpointermove = event => {
    const rect = trace.getBoundingClientRect();
    const x = (event.clientX - rect.left) / rect.width * 240;
    let nearest = 0;
    for (let i=1;i<visible.length;i++)
      if (Math.abs(visible[i].x-x) < Math.abs(visible[nearest].x-x)) nearest=i;
    select(nearest);
  };
  trace.onpointerleave = trace.onblur = () => select(visible.length-1);
  trace.onkeydown = event => {
    const index = Number(trace.getAttribute('aria-valuenow'));
    const target = {Home:0,End:visible.length-1,ArrowLeft:index-1,ArrowRight:index+1}[event.key];
    if (!Number.isInteger(target)) return;
    event.preventDefault();
    select(Math.min(visible.length-1,Math.max(0,target)));
  };
  return {id,units,number,trace,hint,bounds,marker:trace.querySelector('circle')};
});

function select(index) {
  const row = visible[index];
  if (!row) return;
  focused = index === visible.length-1 ? undefined : row.time;
  stamp.textContent = (focused == null ? 'Latest · ' : '') + localTime(row);
  for (const plot of plots) {
    const {id,number,units,trace,marker,y} = plot;
    const value = row[id];
    number.textContent = valueText(value,units);
    trace.setAttribute('aria-valuenow',index);
    trace.setAttribute('aria-valuetext',stamp.textContent+', '+number.textContent);
    trace.querySelector('.guide').setAttribute('d',focused == null ? '' : 'M'+row.x+' 4V68');
    marker.style.display = Number.isFinite(value) ? '' : 'none';
    if (Number.isFinite(value)) {
      marker.setAttribute('cx',row.x);
      marker.setAttribute('cy',y(value));
    }
  }
}

function draw() {
  visible = recent(samples,Number(range.value));
  if (!visible.length) return;
  const start = visible[0].time;
  const span = visible.at(-1).time-start;
  for (const row of visible) row.x = span ? 4+232*(row.time-start)/span : 120;
  document.querySelector('#sample-start').textContent = localTime(visible[0]);
  for (const plot of plots) {
    const {id,units,trace,bounds,hint} = plot;
    const values = visible.map(row=>row[id]).filter(Number.isFinite);
    const low = Math.min(...values), high = Math.max(...values);
    const padding = Math.max((high-low)*.12, high*.04, .01);
    const min = id === 'load' ? 0 : Math.max(0,low-padding);
    const max = id === 'load' ? 100 : high+padding;
    plot.y = value => (67-62*(value-min)/(max-min)).toFixed(2);
    let path = '', throttle = '', connected = false;
    for (const row of visible) {
      if (id === 'clock' && row.throttled) throttle += 'M'+row.x+' 69v3';
      if (!Number.isFinite(row[id])) { connected = false; continue; }
      path += (connected && !row.gap ? 'L' : 'M')+row.x.toFixed(2)+' '+plot.y(row[id])+'h0';
      connected = true;
    }
    trace.querySelector('.series').setAttribute('d',path);
    trace.querySelector('.throttle').setAttribute('d',throttle);
    trace.setAttribute('aria-valuemax',visible.length-1);
    hint.textContent = values.length ? '' : 'Unavailable';
    bounds.textContent = values.length ? 'Min '+formatter.format(low)+' · Max '+valueText(high,units) : '';
  }
  const index = visible.findIndex(row=>row.time === focused);
  select(index === -1 ? visible.length-1 : index);
}

range.onchange = draw;
export function requestHardware(id) {
  return observations(samples,id);
}
export function updateGpu(metrics, before, loads, time, slots) {
  capture(samples,metrics,before,loads,time,slots);
  draw();
}

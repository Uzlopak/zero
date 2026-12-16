export const get = id => document.getElementById(id);
export const set = (id, value) => get(id).textContent = value;
const decimal = new Intl.NumberFormat(undefined, {maximumFractionDigits:2});
export const fmt = value => Number.isFinite(value) ? decimal.format(value) : '—';
export const pct = value => value == null ? '—' : fmt(value)+'%';
export const ms = duration => duration == null ? '—' : duration >= 1000 ? fmt(duration/1000)+' s' : fmt(duration)+' ms';
export const title = text => text[0].toUpperCase()+text.slice(1);
export function node(tag, text = '', className = '') {
  const element = document.createElement(tag);
  element.className = className;
  element.textContent = text;
  return element;
}

export function stateTag(row) {
  const state = row.finish_reason ?? row.phase;
  return node('span',state === 'prompt' ? 'Prefill' : title(state),'tag '+(row.phase ? 'running' : state));
}

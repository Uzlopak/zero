import { parseMetrics } from './metrics.mjs';
import { get } from './display.mjs';
import { render, renderIdentity } from './view.mjs';
import { paintExperts, renderExperts } from './experts.mjs';

let token = '';
let dark = matchMedia('(prefers-color-scheme: dark)').matches;
try {
  const config = JSON.parse(localStorage.getItem('LlamaUi.config') || '{}');
  token = config.apiKey?.trim() || '';
  const theme = localStorage.getItem('zero.console.theme') ?? config.theme;
  if (theme === 'light' || theme === 'dark') dark = theme === 'dark';
} catch { /* Storage is optional for direct access. */ }
document.documentElement.classList.toggle('dark',dark);
get('theme').onclick = () => {
  const enabled = document.documentElement.classList.toggle('dark');
  paintExperts();
  try { localStorage.setItem('zero.console.theme', enabled ? 'dark' : 'light'); } catch {}
};

let before;
let timer;
let paused = false;
let loading = false;
const unauthorized = new Error('API key required');
async function read(endpoint, signal) {
  const response = await fetch('./'+endpoint, {
    signal, cache:'no-store', redirect:'error',
    headers: token ? {Authorization:'Bearer '+token} : {}
  });
  if (response.status === 401) throw unauthorized;
  if (!response.ok) throw new Error('Server unavailable');
  if (endpoint === 'metrics') return parseMetrics(await response.text());
  if (endpoint === 'experts') return response.json();
  const rows = await response.json();
  if (!Array.isArray(rows)) throw new Error('Invalid response');
  return rows;
}

function status(label, style = '') {
  get('state').textContent = label;
  get('state').className = style;
  get('live-status').textContent = label === 'Live' ? '' : label === 'Offline' ? 'Offline · Showing the last sample' : label;
}
function schedule() {
  clearTimeout(timer);
  if (!paused && !document.hidden && get('login').hidden)
    timer = setTimeout(refresh, Number(get('interval').value));
}

async function refresh() {
  if (loading) return;
  const experts = location.hash === '#experts';
  loading = true;
  clearTimeout(timer);
  get('refresh-request').disabled = get('refresh').disabled = true;
  const controller = new AbortController();
  const timeout = setTimeout(()=>controller.abort(), 8000);
  try {
    const metrics = await read('metrics',controller.signal);
    const sampleTime = performance.now();
    const snapshot = experts ? await read('experts',controller.signal) :
      await Promise.all(['slots','queue','requests'].map(name=>read(name,controller.signal)));
    get('login').hidden = get('error').hidden = true;
    get('dashboard').hidden = false;
    renderIdentity(metrics);
    if (experts) {
      renderExperts(snapshot);
      before = undefined;
    } else {
      render(metrics,before,...snapshot,sampleTime);
      before = { metrics, slots:snapshot[0], sampleTime };
    }
    get('updated').textContent = new Date().toLocaleTimeString();
    status(paused ? 'Paused' : 'Live',paused ? '' : 'live');
  } catch (error) {
    controller.abort();
    before = undefined;
    if (error === unauthorized) {
      get('inspector').close();
      get('dashboard').hidden = true;
      get('model').textContent = get('context').textContent = '';
      get('login').hidden = false;
      get('error').hidden = !token;
      get('error').textContent = 'Check your API key and try again.';
      token = '';
      status('Locked');
    } else {
      status('Offline','stale');
      get('error').textContent = 'Unable to refresh statistics. Check the server connection.';
      get('error').hidden = false;
    }
  } finally {
    clearTimeout(timeout);
    get('refresh-request').disabled = get('refresh').disabled = loading = false;
    if (experts !== (location.hash === '#experts') && get('login').hidden) refresh();
    else schedule();
  }
}

get('login').onsubmit = event => {
  event.preventDefault();
  if (loading) return;
  token = get('key').value.trim();
  get('key').value = '';
  refresh();
};
get('pause').onclick = () => {
  paused = !paused;
  before = undefined;
  const button = get('pause');
  button.title = paused ? 'Resume updates' : 'Pause updates';
  button.setAttribute('aria-label',button.title);
  button.querySelector('path').setAttribute('d',paused ? 'M6 4v16l13-8Z' : 'M8 5v14M16 5v14');
  if (!paused) return refresh();
  clearTimeout(timer);
  if (get('error').hidden && get('login').hidden) status('Paused');
};
get('refresh-request').onclick = get('refresh').onclick = refresh;
get('interval').onchange = schedule;
document.addEventListener('visibilitychange',()=>{
  before = undefined;
  clearTimeout(timer);
  if (!document.hidden && !paused && get('login').hidden) refresh();
});
function showView() {
  get('inspector').close();
  const experts = location.hash === '#experts';
  get('expert-view').hidden = !experts;
  get('overview-view').hidden = experts;
  for (const id of ['overview-link','experts-link']) get(id).removeAttribute('aria-current');
  get(experts?'experts-link':'overview-link').setAttribute('aria-current','page');
  if (get('login').hidden) refresh();
}
window.addEventListener('hashchange',showView);
showView();

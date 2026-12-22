import { activity, layerStats, cellAt, hexGrid } from './expert-data.mjs';

const get=id=>document.getElementById(id);
const set=(id,text)=>get(id).textContent=text;
const phase=get('expert-phase'), windowSelect=get('expert-window');
const map=get('expert-map'), cursor=get('expert-cursor'), top=get('expert-top');
const zoom=get('expert-zoom');
const format=new Intl.NumberFormat(undefined,{maximumFractionDigits:2}).format;
const percent=rate=>format(100*rate)+'%';
let data, sample, cell={layer:0,expert:0};

export function paintExperts() {
  if (!data || !map.clientWidth) return;
  const {layers,experts,counts,peak}=data;
  const grid=hexGrid(layers,experts);
  const ratio=Math.max(2,window.devicePixelRatio || 1);
  map.width=Math.round(map.clientWidth*ratio);
  map.height=Math.round(map.clientHeight*ratio);
  const ctx=map.getContext('2d');
  const style=getComputedStyle(map);
  const blue=style.getPropertyValue('--blue'), empty=style.getPropertyValue('--subtle');
  const w=map.width/grid.width,h=map.height/grid.height;
  const hex=new Path2D();
  for (let i=0;i<6;i++) hex.lineTo(.92*Math.cos(i*Math.PI/3),.92*Math.sin(i*Math.PI/3));
  hex.closePath();
  for (let i=0;i<counts.length;i++) {
    const {x,y}=grid.center(Math.floor(i/experts),i%experts);
    ctx.setTransform(w,0,0,h,x*w,y*h);
    ctx.fillStyle=counts[i]?blue:empty;
    ctx.globalAlpha=counts[i]?Math.sqrt(counts[i]/peak):1;
    ctx.fill(hex);
  }
}
new ResizeObserver(paintExperts).observe(map);

function axes() {
  const {layers,experts}=data;
  const chart=map.closest('.expert-chart');
  const grid=hexGrid(layers,experts);
  chart.style.minWidth=(48+Math.max(200,experts*3.5)*Number(zoom.value))+'px';
  chart.style.width='calc('+zoom.value*100+'% - '+(zoom.value-1)*48+'px)';
  map.style.aspectRatio=grid.width+' / '+grid.height;
  for (const [id,size,vertical] of [['layer-axis',layers,true],['expert-axis',experts,false]]) {
    const axis=get(id);
    axis.replaceChildren();
    const ticks=Math.min(size-1,vertical?8:Math.max(1,Math.min(8,Math.floor(map.clientWidth/70))));
    for (let i=0;i<=ticks;i++) {
      const index=i===ticks ? size-1 : Math.round(i*size/ticks);
      const label=document.createElement('span');
      label.textContent=(vertical?'L':index===0?'Expert ':'')+index;
      if (vertical) label.style.top=(grid.center(index,0).y/grid.height*100)+'%';
      else if (i===0) label.style.left='0';
      else if (i===ticks) label.style.right='0';
      else {
        label.style.left=(grid.center(0,index).x/grid.width*100)+'%';
        label.style.transform='translateX(-50%)';
      }
      axis.append(label);
    }
  }
}

function layerDetails() {
  const {active,peakRatio,top:leaders}=layerStats(data,cell.layer);
  set('expert-layer','Layer '+cell.layer);
  set('expert-active',format(active)+' / '+data.experts);
  set('expert-skew',peakRatio ? format(peakRatio)+'×' : '—');
  const focus=top.contains(document.activeElement) ? [...top.children].indexOf(document.activeElement) : -1;
  top.replaceChildren();
  for (const {id,count} of leaders) {
    const item=document.createElement('button');
    const label=document.createElement('span'), bar=document.createElement('progress');
    const rate=percent(data.rows ? count/data.rows : 0);
    label.textContent='#'+id;
    bar.max=data.rows;
    bar.value=count;
    item.dataset.expert=id;
    item.setAttribute('aria-label','Expert '+id+' · '+rate);
    item.append(label,bar,rate);
    item.onclick=()=>inspect({layer:cell.layer,expert:id},true);
    top.append(item);
  }
  top.children[focus]?.focus({preventScroll:true});
}

function inspect(next, scroll=false, redraw=false) {
  const changed=cell.layer!==next.layer;
  cell=next;
  const {layer,expert}=cell;
  const index=layer*data.experts+expert;
  const count=data.counts[index];
  const text='Layer '+layer+' · Expert '+expert+' · '+format(count)+' of '+format(data.rows)+
    (data.rows===1?' row':' rows')+' ('+percent(data.rows ? count/data.rows : 0)+')';
  set('expert-reading',text);
  map.setAttribute('aria-valuenow',index);
  map.setAttribute('aria-valuetext',text);
  const grid=hexGrid(data.layers,data.experts);
  const {x,y}=grid.center(layer,expert);
  cursor.style.left=(x/grid.width*100)+'%';
  cursor.style.top=(y/grid.height*100)+'%';
  cursor.style.width=(200/grid.width)+'%';
  cursor.style.height=(100*Math.sqrt(3)/grid.height)+'%';
  if (changed || redraw) layerDetails();
  for (const entry of top.children) entry.setAttribute('aria-pressed',Number(entry.dataset.expert)===expert);
  if (scroll) cursor.scrollIntoView({block:'nearest',inline:'nearest'});
}

function display() {
  const enabled=sample?.enabled===true;
  const previous=data;
  data=activity(sample,phase.value,windowSelect.value);
  get('expert-controls').hidden=!enabled;
  // The map is there before anything has been routed: its shape is known from the start.
  get('expert-content').hidden=!data;
  get('expert-message').hidden=!!data?.rows;
  set('expert-shape',data ? data.layers+' layers · '+data.experts+' experts per layer · Top '+data.used+' per row' : '');
  set('expert-note',data ? 'Target model across all slots. Prefill excludes reused tokens. Decode includes rejected drafts evaluated by the verifier.' : '');
  if (!data?.rows) {
    set('expert-message',!enabled ? 'Expert activity is unavailable on this backend.' :
      data ? 'Waiting for '+phase.value+' rows' : 'Expert counters unavailable');
  }
  if (!data) return;
  const {rows,layers,experts,peak}=data;
  set('expert-rows',format(rows)+' evaluated '+(rows===1?'row':'rows')+' · Selection rate by layer and expert');
  set('expert-peak',percent(rows ? peak/rows : 0)+' peak');
  map.setAttribute('aria-valuemax',data.counts.length-1);
  if (previous?.layers!==layers || previous?.experts!==experts) {
    axes();
    cell={layer:0,expert:0};
  }
  paintExperts();
  inspect(cell,false,true);
}

export function renderExperts(snapshot) {
  if (!sample && snapshot?.prefill?.rows && !snapshot.decode?.rows) phase.value='prefill';
  sample=snapshot;
  display();
}
phase.onchange=windowSelect.onchange=display;
zoom.onchange=()=>{
  if (!data) return;
  axes();
  paintExperts();
  inspect(cell,true);
};

map.onpointerdown=map.onpointermove=event=>{
  if (!data) return;
  const box=map.getBoundingClientRect();
  inspect(cellAt((event.clientX-box.left)/box.width,(event.clientY-box.top)/box.height,data.layers,data.experts));
};
map.onkeydown=event=>{
  if (!data) return;
  const {layer,expert}=cell;
  const next={ArrowLeft:[layer,expert-1],ArrowRight:[layer,expert+1],ArrowUp:[layer-1,expert],
    ArrowDown:[layer+1,expert],Home:[0,0],End:[data.layers-1,data.experts-1]}[event.key];
  if (!Array.isArray(next)) return;
  event.preventDefault();
  inspect({layer:Math.max(0,Math.min(next[0],data.layers-1)),expert:Math.max(0,Math.min(next[1],data.experts-1))},true);
};

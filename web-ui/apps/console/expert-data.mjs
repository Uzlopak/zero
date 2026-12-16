// Both matrices are layer-major. One top-k selection can include an expert at
// most once, so count / evaluated rows is its selection rate.
export function activity(snapshot, phase, window) {
  if (!snapshot?.enabled) return null;
  const {layers, experts, used} = snapshot;
  const latest = window === 'latest';
  const rows = snapshot[phase]?.[latest ? 'latest_rows' : 'rows'];
  const counts = snapshot[phase]?.[latest ? 'latest' : 'counts'];
  if (![layers, experts, used].every(n=>Number.isInteger(n) && n>0) ||
      layers>1024 || experts>256 || used>experts || !Number.isSafeInteger(rows) || rows<0 ||
      !Array.isArray(counts) || counts.length!==layers*experts) return null;
  let peak=0;
  for (const n of counts) {
    if (!Number.isSafeInteger(n) || n<0 || n>rows) return null;
    peak=Math.max(peak,n);
  }
  return {layers, experts, used, rows, counts, peak};
}

export function layerStats(data, layer) {
  const {counts,experts,rows,used}=data;
  const active=counts.slice(layer*experts,(layer+1)*experts)
    .map((count,id)=>({id,count})).filter(entry=>entry.count)
    .sort((a,b)=>b.count-a.count || a.id-b.id);
  return {active:active.length,top:active.slice(0,8),
    peakRatio:rows ? active[0]?.count*experts/(rows*used) : null};
}

// Flat-topped hexagons of radius one. Odd columns sit half a layer lower.
export function hexGrid(layers,experts) {
  const h=Math.sqrt(3);
  return {
    width:1.5*experts+.5, height:(layers+(experts>1 ? .5 : 0))*h,
    center:(layer,expert)=>({x:1+1.5*expert,y:h*(layer+.5+.5*(expert%2))})
  };
}

export function cellAt(x,y,layers,experts) {
  const grid=hexGrid(layers,experts);
  const px=x*grid.width, py=y*grid.height;
  const near=Math.max(0,Math.min(experts-1,Math.round((px-1)/1.5)));
  // A sloping edge can cross into the next column. Compare the nearest
  // center in each neighboring column, including along the outer edges.
  let distance=Infinity,cell;
  for (let expert=Math.max(0,near-1);expert<=Math.min(experts-1,near+1);expert++) {
    const row=Math.round(py/Math.sqrt(3)-.5-.5*(expert%2));
    const layer=Math.max(0,Math.min(layers-1,row));
    const center=grid.center(layer,expert);
    const d=(center.x-px)**2+(center.y-py)**2;
    if (d<distance) {distance=d;cell={layer,expert};}
  }
  return cell;
}

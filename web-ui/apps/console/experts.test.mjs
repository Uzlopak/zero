import test from 'node:test';
import assert from 'node:assert/strict';
import { activity, layerStats, cellAt, hexGrid } from './expert-data.mjs';

const phase = {rows:4,counts:[4,2,2,0, 2,2,2,2],latest_rows:1,latest:[1,0,1,0, 0,1,0,1]};
const snapshot = {enabled:true,layers:2,experts:4,used:2,prefill:phase,
  decode:{rows:0,counts:Array(8).fill(0),latest_rows:0,latest:Array(8).fill(0)}};

test('separate phase and latest pass, normalize by evaluated rows',()=>{
  const data = activity(snapshot,'prefill','total');
  assert.equal(data.rows,4);
  assert.deepEqual(layerStats(data,0).top.map(x=>[x.id,x.count]),[[0,4],[1,2],[2,2]]);
  assert.equal(layerStats(data,0).active,3);
  assert.equal(layerStats(data,0).peakRatio,2);
  assert.equal(layerStats(data,1).peakRatio,1);
  assert.equal(activity(snapshot,'prefill','latest').rows,1);
  assert.equal(activity(snapshot,'decode','total').rows,0);
  assert.equal(activity({enabled:false},'decode','total'),null);
  assert.equal(activity({...snapshot,layers:3},'prefill','latest'),null);
});

test('each corner maps to the correct layer and expert',()=>{
  assert.deepEqual(cellAt(0,0,2,256),{layer:0,expert:0});
  assert.deepEqual(cellAt(.999,.999,40,256),{layer:39,expert:255});
  assert.deepEqual(cellAt(1,1,40,256),{layer:39,expert:255});
});

test('hexagon centers and sloping edges select the closest expert',()=>{
  const grid=hexGrid(40,256);
  for (let layer=0;layer<40;layer++) for (let expert=0;expert<256;expert++) {
    const {x,y}=grid.center(layer,expert);
    assert.deepEqual(cellAt(x/grid.width,y/grid.height,40,256),{layer,expert});
  }
  // With radius one the first hexagon reaches x=2 at its midpoint,
  // but the same column at the next half row belongs to expert 1.
  assert.deepEqual(cellAt(1.9/grid.width,.866/grid.height,40,256),{layer:0,expert:0});
  assert.deepEqual(cellAt(1.9/grid.width,1.63/grid.height,40,256),{layer:0,expert:1});
});

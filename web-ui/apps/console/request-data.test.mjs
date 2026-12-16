import {test} from 'node:test';
import assert from 'node:assert/strict';
import {requestRows, timeline, observations} from './request-data.mjs';
import {capture} from './history.mjs';

test('polls can straddle admissions and completions, newest state wins by ID', () => {
  const slots = [{request_id:'a',is_processing:true,phase:'thinking',total:70,cache:15,n_decoded:2},
    {request_id:'b',is_processing:true,phase:'prompt',processed:22,total:80,cache:12},
    {request_id:null,is_processing:false}];
  const queue = [{request_id:'b',position:1},{request_id:'c',position:2,queue_ms:10}];
  const done = {request_id:'a',finish_reason:'abort'};
  const rows = requestRows(slots,queue,[done]);
  assert.deepEqual(rows.map(r=>r.request_id),['b','c','a']);
  assert.equal(rows[0].prompt_tokens,80);
  assert.equal(rows[0].cached_tokens,12);
  assert.equal(rows[1].phase,'queued');
  assert.equal(rows[2],done);
  assert.equal(requestRows(slots,[],[])[0].completion_tokens,2);
});

test('queue is part of wait and wait is part of first token time', () => {
  const row = {queue_ms:25,wait_ms:30,ttft_ms:80,duration_ms:120};
  assert.deepEqual(timeline(row),[['Preparation',5],['Queue',25],['Slot to first token',50],['After first token',40]]);
  assert.deepEqual(timeline({...row,ttft_ms:null}),[['Preparation',5],['Queue',25],['After admission',90]]);
  assert.deepEqual(timeline({...row,queue_ms:32}),[]);
  assert.deepEqual(timeline({...row,ttft_ms:130}),[]);
  assert.deepEqual(timeline({duration_ms:4}),[]);
  assert.equal(timeline({...row,queue_ms:0})[1][1],0);
});

test('hardware uses matching active polls and excludes deltas spanning unrelated work or pauses', () => {
  const rows = [];
  let before;
  function sample(time,id,clock,loads,gap=false) {
    const metrics = {gpu_clock_mhz:clock,experts_loaded:time,expert_cache_loads_total:loads,
      gpu_energy_joules_total:time/100};
    capture(rows,metrics,gap?null:before,[{engine:'ccs',load:time/100}],time,
      [{request_id:id,is_processing:true},{request_id:'other',is_processing:true}]);
    before={metrics,sampleTime:time};
  }
  sample(0,'first',900,10);
  sample(1000,'req',1300,30);
  sample(2000,'req',1500,35);
  sample(3000,'req',1200,55,true);
  sample(4000,'req',1600,1);
  sample(5000,'last',1900,40);
  const data = observations(rows,'req');
  assert.equal(data.count,4);
  assert.deepEqual(data.clock,[1200,1600]);
  assert.deepEqual(data.load,[20,40]);
  assert.deepEqual(data.gpuPower,[10,10]);
  assert.equal(data.gpuTemp,null);
  assert.deepEqual(data.resident,[1000,4000]);
  assert.equal(data.loads,5);
  assert.equal(observations(rows,'first').loads,null);
  assert.equal(observations(rows,'none').count,0);
  assert.equal(observations(rows,'other').count,6);
});

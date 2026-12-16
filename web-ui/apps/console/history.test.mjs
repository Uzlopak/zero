import { test } from 'node:test';
import assert from 'node:assert/strict';
import { power, capture, recent, percentiles, latencyStats } from './history.mjs';

test('power uses measured watts or energy deltas over actual elapsed time', () => {
  assert.equal(power(0, 100, 50, 5), 0);
  assert.equal(power(undefined, 20, 12, 2), 4);
  assert.equal(power(undefined, 10, 10, 3), 0);
  assert.equal(power(undefined, 10, 12, 2), null);
  assert.equal(power(undefined, 20, undefined, 2), null);
  assert.equal(power(undefined, 20, 12, 0), null);
});

test('recorded history is bounded, preserves gaps and keeps package and GPU power separate', () => {
  const metrics = { gpu_energy_joules_total: 20, cpu_package_energy_joules_total: 60 };
  const initial = {gpu_energy_joules_total: 10, cpu_package_energy_joules_total: 30};
  const rows = [];
  capture(rows, initial, null, [], 0);
  capture(rows, metrics, {metrics:initial,sampleTime:0}, [{engine:'ccs',load:94}], 2000);
  assert.equal(rows[1].gpuPower,5);
  assert.equal(rows[1].packagePower,15);
  assert.equal(rows[1].load,94);
  assert.equal(rows[1].gpuTemp,undefined);
  capture(rows, metrics, undefined, [], 90000);
  assert.equal(rows[2].gap,true);
  assert.equal(rows[2].gpuPower,null);
  assert.equal(recent(rows,1).length,1);
  capture(rows, metrics, null, [], 920000);
  assert.equal(rows.length,2);
  for (let time=920001;time<922000;time++) capture(rows,metrics,null,[],time);
  assert.ok(rows.length<=1000);
});

test('nearest-rank latency percentiles exclude missing observations', () => {
  assert.deepEqual(percentiles([100,30,10,20,null,50]), [30,100,100]);
  assert.deepEqual(percentiles([]), [null,null,null]);
});

test('latency percentiles use successful requests and histogram counts weight individual intervals', () => {
  const data = latencyStats([
    {finish_reason:'stop', queue_ms:0, ttft_ms:12, duration_ms:32, itl_ms:{1:2,20:1,'+Inf':0}},
    {finish_reason:'length', queue_ms:5, ttft_ms:20, duration_ms:2000, itl_ms:{1:0,20:2,'+Inf':1}},
    {finish_reason:'stop', queue_ms:10, ttft_ms:null, duration_ms:15, itl_ms:{}},
    {finish_reason:'error', queue_ms:44, ttft_ms:99, duration_ms:9000, itl_ms:{1:20}},
    {finish_reason:'abort', queue_ms:55, ttft_ms:100, duration_ms:8000, itl_ms:{1:10}}
  ]);
  assert.deepEqual(data.queue,[5,10,10]);
  assert.deepEqual(data.first,[12,20,20]);
  assert.deepEqual(data.total,[32,2000,2000]);
  assert.deepEqual(data.bins,[['1',2],['20',3],['+Inf',1]]);
  assert.equal(data.intervals,6);
  assert.equal(latencyStats([]).intervals,0);
});

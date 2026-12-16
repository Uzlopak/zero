import { test } from 'node:test';
import assert from 'node:assert/strict';
import { power, capture, recent, percentiles } from './history.mjs';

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

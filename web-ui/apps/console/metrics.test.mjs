import test from 'node:test';
import assert from 'node:assert/strict';
import { parseMetrics, summary, utilization, percent, liveRate } from './metrics.mjs';

test('escaped model names, dimensions, missing hardware and zero denominators', () => {
  const snapshot = parseMetrics(String.raw`# TYPE zero_build_info gauge
zero_build_info{commit="ffabc",model="test, \"quoted\" \\ server"} 1
zero_requests_finished_total{finish_reason="stop"} 3
zero_requests_finished_total{finish_reason="error"} 1
zero_prefix_cache_query_tokens_total 0
zero_prefix_cache_hit_tokens_total 0
zero_gpu_clock_mhz 1.23e3
zero_draft_position_offered_total{position="2"} 4
zero_draft_position_accepted_total{position="2"} 1
zero_time_to_first_token_seconds_sum 1.5
zero_time_to_first_token_seconds_count 3
zero_gpu_max_clock_mhz NaN`);
  assert.equal(snapshot.build.model, 'test, "quoted" \\ server');
  assert.equal(snapshot.gpu_clock_mhz, 1230);
  assert.equal(snapshot.gpu_max_clock_mhz, undefined);
  const data = summary(snapshot);
  assert.equal(data.finished, 4);
  assert.equal(data.firstTokenMs, 500);
  assert.equal(data.hitRate, null);
  assert.deepEqual(data.positions, [{ position: '2', rate: 25 }]);
  assert.equal(percent(0, 5), 0);
});

test('load uses counter deltas and drops invalid samples on reset', () => {
  const sample = (busy, total) => parseMetrics(`zero_build_info{model="test"} 1
zero_gpu_cycles_total{engine="compute"} ${total}
zero_gpu_busy_cycles_total{engine="compute"} ${busy}`);
  const first = sample(10, 200);
  assert.deepEqual(utilization(null, first), []);
  assert.deepEqual(utilization(first, sample(35, 250)), [{ engine: 'compute', load: 50 }]);
  assert.deepEqual(utilization(first, sample(1, 4)), []);
  assert.deepEqual(utilization(first, first), []);
});

test('live throughput excludes cached tokens and never bridges requests or phases', () => {
  const prior = {request_id:'first', phase:'prompt', processed:512, cache:256, n_decoded:0};
  assert.equal(liveRate(prior,{...prior,processed:1024,cache:384},2000),192);
  const answering = {...prior,phase:'answering',n_decoded:20};
  assert.equal(liveRate(prior,answering,2000),null);
  assert.equal(liveRate(answering,{...answering,request_id:'other'},2000),null);
  assert.equal(liveRate(answering,{...answering,n_decoded:60},2000),20);
});

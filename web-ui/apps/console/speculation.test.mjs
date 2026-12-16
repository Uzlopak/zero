import test from 'node:test';
import assert from 'node:assert/strict';
import { verification, draftPoint, stallStats } from './speculation.mjs';

test('verified prefixes yield exact lengths, including zero and the longest', () => {
  const snapshot = {
    draft_position_offered_total:{1:10,2:7,3:4},
    draft_position_accepted_total:{1:8,2:5,3:2}
  };
  assert.deepEqual(verification(snapshot), {rounds:10, tokens:2.5, lengths:[2,3,3,2]});
  assert.deepEqual(verification({draft_position_offered_total:{1:5},draft_position_accepted_total:{1:0}}),
    {rounds:5,tokens:1,lengths:[5,0]});
  assert.equal(verification({}), null);
  assert.equal(verification({...snapshot,draft_position_accepted_total:{1:8,2:9,3:1}}),null);
  assert.equal(verification({...snapshot,draft_position_accepted_total:{1:8,3:1}}),null);
});

test('acceptance history keeps full rejection distinct from no speculation', () => {
  assert.deepEqual(draftPoint({draft_tokens:6, draft_accepted:0, draft_rounds:3}), {rate:0,tokens:1});
  assert.deepEqual(draftPoint({draft_tokens:6, draft_accepted:5, draft_rounds:2}), {rate:5/6*100,tokens:3.5});
  assert.equal(draftPoint({draft_tokens:0,draft_accepted:0,draft_rounds:0}),null);
  assert.equal(draftPoint({}),null);
});

test('stalls are strictly above the chosen boundary with at most one affected count per reply', () => {
  const rows = [
    {finish_reason:'stop', itl_ms:{80:1,160:2,320:1,1000:1,'+Inf':1},last_gap_ms:7,max_gap_ms:1100},
    {finish_reason:'abort',itl_ms:{'+Inf':2},last_gap_ms:3000,max_gap_ms:3000},
    {finish_reason:'length', itl_ms:{80:1,160:1,320:0,1000:0,'+Inf':0},last_gap_ms:0,max_gap_ms:160},
    {finish_reason:'stop', itl_ms:{'+Inf':0},last_gap_ms:null,max_gap_ms:null}
  ];
  assert.deepEqual(stallStats(rows,160),{count:3,affected:1,intervals:8,last:0,max:1100});
  assert.equal(stallStats(rows,80).affected,2);
  assert.equal(stallStats(rows,1000).count,1);
  assert.deepEqual(stallStats([],160),{count:0,affected:0,intervals:0,last:null,max:null});
});

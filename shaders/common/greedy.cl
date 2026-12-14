// Greedy token selection over one row of logits, in two passes selected by `mode`.
// mode 0: group x scans the 1024-logit tile x and writes its best (id, score bits) to partials[x].
// mode 1: one group merges the `tiles` partials into result[0] = best id, or -1 when nothing is selectable or a logit is poisoned.
// Ordering: finite floats by value, both zero signs tie, ties keep the lowest id; -inf masks a token; NaN or +inf anywhere
// poisons the row (id none, +inf). 128 work-items = 16 subgroups of 8; everything is integer arithmetic, so results are exact.
#define SIGN 0x80000000u
#define POSITIVE_INF 0x7f800000u
#define NEGATIVE_INF (SIGN | POSITIVE_INF)
#define NO_TOKEN 0xffffffffu
#define CHUNK 1024

uint score_key(uint bits) { return (bits & SIGN) != 0 ? 0u - bits : (bits | SIGN); }

void consider(uint2* best, uint* best_key, uint2 candidate) {
  const uint key = score_key(candidate.y);
  if (key > *best_key || (key == *best_key && candidate.x < (*best).x)) { *best = candidate; *best_key = key; }
}

uint2 reduce_subgroup(uint2 best) {
  const uint key = score_key(best.y);
  const uint peak = sub_group_reduce_max(key);
  const uint id = sub_group_reduce_min(key == peak ? best.x : NO_TOKEN);
  const uint bits = sub_group_reduce_max(key == peak && best.x == id ? best.y : 0u);
  return (uint2)(id, bits);
}

__attribute__((intel_reqd_sub_group_size(8), reqd_work_group_size(128, 1, 1)))
kernel void greedy(global const float* logits, global uint2* partials, global int* result, uint vocab, uint mode, uint tiles) {
  // Grid Y selects a verifier row; Y=0 also serves ordinary one-token decoding.
  const size_t row = get_group_id(1);
  logits += row * vocab;
  partials += row * tiles;
  result += row * 16;  // 64-byte row, shared with the sampler's state
  local uint2 subgroup_best[16];
  const uint tile = get_group_id(0), local_index = get_local_id(0), lane = get_sub_group_local_id();
  uint2 best = (uint2)(NO_TOKEN, NEGATIVE_INF);
  uint best_key = score_key(NEGATIVE_INF);
  if (mode == 0) {
    const uint first = tile * CHUNK, end = min(first + CHUNK, vocab);
    #pragma nounroll
    for (uint id = first + local_index; id < end; id += 128) {
      const uint bits = as_uint(logits[id]);
      if ((bits & ~SIGN) >= POSITIVE_INF) {
        if (bits != NEGATIVE_INF) { best = (uint2)(NO_TOKEN, POSITIVE_INF); break; }  // a bad logit outranks every candidate
        continue;
      }
      uint2 candidate = (uint2)(id, bits);
      consider(&best, &best_key, candidate);
    }
  } else {
    #pragma nounroll
    for (uint i = local_index; i < tiles; i += 128) consider(&best, &best_key, partials[i]);
  }
  best = reduce_subgroup(best);
  if (lane == 0) subgroup_best[get_sub_group_id()] = best;
  barrier(CLK_LOCAL_MEM_FENCE);
  if (get_sub_group_id() != 0) return;
  best = (uint2)(NO_TOKEN, NEGATIVE_INF);
  best_key = score_key(NEGATIVE_INF);
  for (uint s = lane; s < 16; s += 8) consider(&best, &best_key, subgroup_best[s]);
  best = reduce_subgroup(best);
  if (lane == 0) {
    if (mode == 0) partials[tile] = best;
    else result[0] = best.x == NO_TOKEN ? -1 : (int)best.x;
  }
}

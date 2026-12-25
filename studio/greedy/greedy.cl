// Greedy token selection over one row of logits, in two passes selected by `mode`.
// mode 0: group x scans the 1024-logit tile x and writes its best (id, score bits) to partials[x].
// mode 1: one group merges the row's partials into result[0] = best id, or -1 when nothing is selectable or a logit is poisoned.
// Ordering: finite floats by value, both zero signs tie, ties keep the lowest id; -inf masks a token; NaN or +inf anywhere
// poisons the row (id none, +inf). A group is one SIMD8 subgroup, so nothing is shared. `tiles` must be ceil(vocab / 1024): the
// assembly works it out from vocab. This baseline gives the assembly's bits; the block loads and the wider lanes are only in the .asm.
#define SIGN 0x80000000u
#define POSITIVE_INF 0x7f800000u
#define NEGATIVE_INF (SIGN | POSITIVE_INF)
#define NO_TOKEN 0xffffffffu
#define CHUNK 1024

uint score_key(uint bits) { return (bits & SIGN) != 0 ? 0u - bits : (bits | SIGN); }

__attribute__((intel_reqd_sub_group_size(8), reqd_work_group_size(8, 1, 1)))
kernel void greedy(global const float* logits, global uint2* partials, global int* result, uint vocab, uint mode, uint tiles) {
  // Grid Y selects a verifier row; Y=0 also serves ordinary one-token decoding.
  const size_t row = get_group_id(1);
  logits += row * vocab;
  partials += row * tiles;
  result += row * 16;  // 64-byte row, shared with the sampler's state
  const uint tile = get_group_id(0), first = mode == 0 ? tile * CHUNK : 0;
  const uint end = mode == 0 ? min(first + CHUNK, vocab) : tiles;
  uint2 best = (uint2)(NO_TOKEN, NEGATIVE_INF);
  uint bad = 0;
  #pragma nounroll
  for (uint i = first + get_local_id(0); i < end; i += 8) {
    const uint2 candidate = mode == 0 ? (uint2)(i, as_uint(logits[i])) : partials[i];
    if ((candidate.y & ~SIGN) >= POSITIVE_INF) { bad |= candidate.y != NEGATIVE_INF; continue; }
    if (score_key(candidate.y) > score_key(best.y)) best = candidate;
  }
  const uint key = score_key(best.y), peak = sub_group_reduce_max(key);
  const uint id = sub_group_reduce_min(key == peak ? best.x : NO_TOKEN);
  const uint bits = sub_group_reduce_max(key == peak && best.x == id ? best.y : 0u);
  best = sub_group_reduce_max(bad) != 0 ? (uint2)(NO_TOKEN, POSITIVE_INF) : (uint2)(id, bits);
  if (get_sub_group_local_id() != 0) return;
  if (mode == 0) partials[tile] = best;
  else result[0] = (int)best.x;
}

// The `used` largest of `experts` logits, largest first (the lower index wins a tie), with their
// softmax probabilities renormalized over the chosen ones. One subgroup of 16: lane L holds the
// logits L, L + 16, ... (at most 16 of them: experts <= 256) in registers, loaded once; each round
// takes the best one after the previous choice. The conditions are bitwise and the updates selects:
// short-circuit logic made a branch per value and round, which cost far more than the comparisons.
// routes: `used` expert indices, then `used` FP32 weights. used <= 16. One workgroup per token: token
// t reads logits[t * experts..] and writes routes[t * 2 * used..].
#define MAX 16
__attribute__((intel_reqd_sub_group_size(16), reqd_work_group_size(16, 1, 1)))
kernel void moe_top(global const float* all_logits, global uint* all_routes, uint experts, uint used) {
  const uint lane = get_sub_group_local_id();
  global const float* logits = all_logits + (size_t)get_group_id(0) * experts;
  global uint* routes = all_routes + (size_t)get_group_id(0) * 2 * used;
  global float* weights = (global float*)routes + used;
  float values[MAX];
  #pragma unroll
  for (uint j = 0; j < MAX; ++j) {
    const uint i = lane + 16 * j;
    const float v = logits[min(i, experts - 1)];  // every lane loads; values past the end never win
    values[j] = i < experts ? v : -INFINITY;
  }
  float previous = INFINITY, largest = 0.0f, total = 0.0f, mine_weight = 0.0f;  // lane = slot keeps its weight
  uint chosen = 0;
  for (uint slot = 0; slot < used; ++slot) {
    float mine = -INFINITY;
    uint at = 0xffffffffu;
    #pragma unroll
    for (uint j = 0; j < MAX; ++j) {
      const uint i = lane + 16 * j;
      const float v = values[j];
      const int after = (slot == 0) | (v < previous) | ((v == previous) & (i > chosen));
      const int take = after & (v > mine) & (i < experts);
      mine = take ? v : mine;
      at = take ? i : at;
    }
    previous = sub_group_reduce_max(mine);
    chosen = sub_group_reduce_min(mine == previous ? at : 0xffffffffu);
    if (slot == 0) largest = previous;
    const float weight = exp(previous - largest);
    total += weight;
    if (lane == slot) mine_weight = weight;
    if (lane == 0) routes[slot] = chosen;
  }
  if (lane < used) weights[lane] = mine_weight / total;
}

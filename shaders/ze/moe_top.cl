// The `used` largest of `experts` logits, largest first (the lower index wins a tie), with their
// softmax probabilities renormalized over the chosen ones. One subgroup of 16: lane L scans the
// logits L, L + 16, ...; each round takes the best one after the previous choice. No private arrays,
// which the compiler would put in scratch memory.
// routes: `used` expert indices, then `used` FP32 weights. used <= 16. One workgroup per token: token
// t reads logits[t * experts..] and writes routes[t * 2 * used..].
__attribute__((intel_reqd_sub_group_size(16), reqd_work_group_size(16, 1, 1)))
kernel void moe_top(global const float* all_logits, global uint* all_routes, uint experts, uint used) {
  const uint lane = get_sub_group_local_id();
  global const float* logits = all_logits + (size_t)get_group_id(0) * experts;
  global uint* routes = all_routes + (size_t)get_group_id(0) * 2 * used;
  global float* weights = (global float*)routes + used;
  float previous = INFINITY, largest = 0.0f, total = 0.0f, mine_weight = 0.0f;  // lane = slot keeps its weight
  uint chosen = 0;
  for (uint slot = 0; slot < used; ++slot) {
    float mine = -INFINITY;
    uint at = 0xffffffffu;
    for (uint i = lane; i < experts; i += 16) {
      const float v = logits[i];
      if ((slot == 0 || v < previous || (v == previous && i > chosen)) && v > mine) { mine = v; at = i; }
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

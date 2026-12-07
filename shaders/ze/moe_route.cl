// The `used` largest of `experts` logits, largest first (the lower index wins a tie), with their
// softmax probabilities renormalized over the chosen ones. One work-item.
// routes: `used` expert indices, then `used` FP32 weights.
__attribute__((intel_reqd_sub_group_size(8), reqd_work_group_size(1, 1, 1)))
kernel void moe_route(global const float* logits, global uint* routes, uint experts, uint used) {
  float previous = INFINITY, largest = 0.0f, total = 0.0f;
  uint chosen = 0;
  for (uint slot = 0; slot < used; ++slot) {
    float best = -INFINITY;
    uint at = 0;
    for (uint e = 0; e < experts; ++e) {
      const float v = logits[e];
      // Only values after the previous choice in (value descending, index ascending) order.
      const bool later = slot == 0 || v < previous || (v == previous && e > chosen);
      if (later && v > best) { best = v; at = e; }
    }
    previous = best;
    chosen = at;
    if (slot == 0) largest = best;
    const float weight = exp(best - largest);
    routes[slot] = at;
    ((global float*)routes)[used + slot] = weight;
    total += weight;
  }
  for (uint slot = 0; slot < used; ++slot) ((global float*)routes)[used + slot] /= total;
}

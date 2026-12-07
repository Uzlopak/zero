// Groups a batch's routes by expert. routes: per token `used` expert indices then `used` weights.
// counts[e] = tokens that chose expert e; order[e * capacity + i] = token * used + slot of the i-th,
// in token order. A token chooses an expert at most once, so a list never exceeds `capacity` tokens.
// One work-item per expert.
__attribute__((intel_reqd_sub_group_size(16), reqd_work_group_size(16, 1, 1)))
kernel void moe_group(global const uint* routes, global uint* counts, global uint* order, uint tokens, uint used,
                      uint capacity) {
  const uint expert = get_global_id(0);
  uint count = 0;
  for (uint t = 0; t < tokens; ++t)
    for (uint s = 0; s < used; ++s)
      if (routes[t * 2 * used + s] == expert) order[expert * capacity + count++] = t * used + s;
  counts[expert] = count;
}

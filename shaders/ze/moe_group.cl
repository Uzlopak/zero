// Groups a batch's routes by expert. routes: per token `used` expert indices then `used` weights.
// counts[e] = tokens that chose expert e; order[e * capacity + i] = token * used + slot of the i-th,
// in token order. A token chooses an expert at most once, so a list never exceeds `capacity` tokens.
// starts[e] = where list e begins in the tiled activations (moe_tile_f16): the lists before it, each
// rounded up to whole tiles of 8 entries.
// One work-group (at most 1024 experts), one work-item per expert; a token's indices are loaded once
// per subgroup (used <= 16) and broadcast.
__attribute__((intel_reqd_sub_group_size(16)))
kernel void moe_group(global const uint* routes, global uint* counts, global uint* order, global uint* starts,
                      uint tokens, uint used, uint capacity) {
  const uint expert = get_global_id(0);
  uint count = 0;
  const uint lane = get_sub_group_local_id();
  for (uint t = 0; t < tokens; ++t) {
    const uint route = lane < used ? routes[t * 2 * used + lane] : 0xffffffffu;
    for (uint s = 0; s < used; ++s)
      if (sub_group_broadcast(route, s) == expert) order[expert * capacity + count++] = t * used + s;
  }
  counts[expert] = count;
  // Exclusive scan of the rounded counts: within the subgroup, then the totals of the subgroups before.
  local uint totals[64];
  const uint rounded = (count + 7u) & ~7u, within = sub_group_scan_exclusive_add(rounded), sg = get_sub_group_id();
  if (lane == get_sub_group_size() - 1) totals[sg] = within + rounded;
  barrier(CLK_LOCAL_MEM_FENCE);
  uint before = 0;
  for (uint s = 0; s < sg; ++s) before += totals[s];
  starts[expert] = before + within;
}

// Groups a batch's routes by expert. routes: per token `used` expert indices then `used` weights.
// counts[e] = tokens that chose expert e; order[e * capacity + i] = token * used + slot of the i-th,
// in token order. A token chooses an expert at most once, so a list never exceeds `capacity` tokens.
// starts[e] = where list e begins in the tiled activations (moe_tile_f16): the lists before it, each
// rounded up to whole tiles of 8 entries.
// One work-group (at most 1024 experts), one work-item per expert, used <= 16. The tokens go in windows
// of 32 * words (256 at 256 experts). Mark: the work-items share the window's choices; choice (t, s) of
// expert e sets bit t of e's bitmap and puts s in nibble t of e's slot words. Emit: each work-item walks
// its own bitmap in token order and reads each slot back, so it touches its own entries only.
__attribute__((intel_reqd_sub_group_size(8)))
kernel void moe_group(global const uint* routes, global uint* counts, global uint* order, global uint* starts,
                      global const uint* live, uint used, uint capacity) {
  const uint tokens = *live;  // in memory, so that one recording serves every number of tokens
  local uint bits[2048];   // [expert][words]: bit t % 32 of word t / 32 = token base + t chose the expert
  local uint slots[8192];  // [expert][4 * words]: nibble t % 8 of word t / 8 = that choice's slot
  local uint totals[128];
  const uint expert = get_local_id(0), experts = get_local_size(0);
  const uint words = min(2048u / experts, 8u), window = 32 * words;
  // i / used as mul_hi(i, ceil(2^32 / used)): exact for i < 2^32 / used, and i < 256 * used here; used == 1 is i itself.
  const uint reciprocal = used > 1 ? 0xFFFFFFFFu / used + 1 : 0;
  global uint* out = order + expert * capacity;
  for (uint base = 0; base < tokens; base += window) {
    const uint entries = min(window, tokens - base) * used;
    for (uint w = expert; w < experts * words; w += experts) bits[w] = 0;
    // Four slot words per store: uint4 w is words 4w..4w+3.
    for (uint w = expert; w < experts * words; w += experts) vstore4((uint4)(0), w, slots);
    barrier(CLK_LOCAL_MEM_FENCE);
    for (uint i = expert; i < entries; i += experts) {
      const uint t = used > 1 ? mul_hi(i, reciprocal) : i, s = i - t * used, e = routes[(base + t) * 2 * used + s];
      if (e >= experts) continue;
      atomic_or(&bits[e * words + t / 32], 1u << (t % 32));
      atomic_or(&slots[e * words * 4 + t / 8], s << 4 * (t % 8));
    }
    barrier(CLK_LOCAL_MEM_FENCE);
    for (uint w = 0; w < words; ++w)
      for (uint mask = bits[expert * words + w]; mask; mask &= mask - 1) {
        const uint t = w * 32 + ctz(mask);
        *out++ = (base + t) * used + (slots[expert * words * 4 + t / 8] >> 4 * (t % 8) & 15u);
      }
    // The next window clears what this one still reads.
    barrier(CLK_LOCAL_MEM_FENCE);
  }
  const uint count = out - (order + expert * capacity);
  counts[expert] = count;
  // Exclusive scan of the rounded counts: within the subgroup, then the totals of the subgroups before.
  const uint rounded = (count + 7u) & ~7u, within = sub_group_scan_exclusive_add(rounded), sg = get_sub_group_id();
  if (get_sub_group_local_id() == get_sub_group_size() - 1) totals[sg] = within + rounded;
  barrier(CLK_LOCAL_MEM_FENCE);
  uint before = 0;
  for (uint s = 0; s < sg; ++s) before += totals[s];
  starts[expert] = before + within;
}

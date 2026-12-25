// ze-options: -cl-intel-greater-than-4GB-buffer-required -DQSA_REPLICATE -DQSA_PARALLEL_RANK
// QSA cell lists for each token of a run (src/reference/qsa.hpp, qwen4_qsa_cells). One workgroup of 128 per token
// (grid x): steps holds the run's per-token entries {position, ...}, 16 bytes each; scores[token] the token's
// block scores (qsa_score, `stride` floats a row); cells[token] a row of `width` dwords: the count, then the
// positions the token attends, ascending.
// - A token that sees at most `blocks` blocks keeps every position 0..position.
// - Otherwise: the blocks whose scores rank in the top `blocks` (the lower block on equal scores), their four
//   positions each in block order, then the unfinished tail. Scores are ranked by their bits as unsigned keys
//   (they are sums of max(x, 0): -0 is cleared to 0 and a NaN counts as 0). The key of the blocks-th largest comes
//   from a most-significant-digit radix select: four passes of 8 bits, each a 256-bin histogram in SLM over the
//   keys matching the digits found so far. Then one pass in block order keeps every key above it and the first
//   `remaining` keys equal to it; one workgroup exclusive scan per 128 blocks places them.
#define POOL 4
uint key(float score) { return isnan(score) ? 0u : as_uint(score) & 0x7fffffffu; }

// Exclusive scan of x over the workgroup in work-item order; *total receives the sum. Every work-item calls it,
// alternating between two `sums`: a call writes the one the call before last read, and every work-item finished
// that read before passing the previous call's barrier.
uint scan(uint x, local uint* sums, uint* total) {
  const uint inner = sub_group_scan_exclusive_add(x), whole = sub_group_reduce_add(x);
  const uint subgroup = get_sub_group_id(), lane = get_sub_group_local_id();
  if (lane == 0) sums[subgroup] = whole;
  barrier(CLK_LOCAL_MEM_FENCE);
  // The 16 subgroup sums across the 8 lanes, two each, so the subgroups before this one are a per-lane select
  // rather than a branch on the (uniform) subgroup index.
  const uint low = sums[lane], high = sums[lane + 8];
  *total = sub_group_reduce_add(low + high);
  return inner + sub_group_reduce_add((lane < subgroup ? low : 0u) + (lane + 8 < subgroup ? high : 0u));
}

__attribute__((intel_reqd_sub_group_size(8), reqd_work_group_size(128, 1, 1)))
kernel void qsa_select(global const float* scores, global uint* cells, global const uint* steps, uint blocks,
                       uint stride, uint width) {
  const uint token = get_group_id(0), lane = get_local_id(0);
  const uint position = steps[token * 4], visible = (position + 1) / POOL;
  scores += token * stride;
  cells += token * width;
  if (visible <= blocks) {  // uniform
    for (uint c = lane; c <= position; c += 128) cells[1 + c] = c;
    if (lane == 0) cells[0] = position + 1;
    return;
  }
  // The installed assembly is built with both switches (the ze-options line above): four histogram copies and the
  // rank's digit found by one scan. One-token decode runs the hand-written qsa_select_decode instead.
#ifdef QSA_REPLICATE
#define COPIES 4
#else
#define COPIES 1
#endif
#ifdef QSA_PARALLEL_RANK
  local uint ranks[16];
#endif
  local uint histogram[2][COPIES * 256], found[2], sums[2][16];
  uint prefix = 0, mask = 0, remaining = blocks;
#ifdef QSA_REPLICATE
  for (uint r = 0; r < COPIES; ++r) {
    histogram[0][r * 256 + lane] = 0;
    histogram[0][r * 256 + lane + 128] = 0;
  }
#else
  histogram[0][lane] = 0;
  histogram[0][lane + 128] = 0;
#endif
  barrier(CLK_LOCAL_MEM_FENCE);
  #pragma nounroll
  for (uint pass = 0; pass < 4; ++pass) {
    const uint buffer = pass & 1, shift = 24 - 8 * pass;
    // The next pass's histogram, cleared now: its last use was two passes back, before the previous pass's
    // barriers, and this pass's barriers order the clearing before the next pass counts.
#ifdef QSA_REPLICATE
    for (uint r = 0; r < COPIES; ++r) {
      histogram[buffer ^ 1][r * 256 + lane] = 0;
      histogram[buffer ^ 1][r * 256 + lane + 128] = 0;
    }
#else
    histogram[buffer ^ 1][lane] = 0;
    histogram[buffer ^ 1][lane + 128] = 0;
#endif
    for (uint b = lane; b < visible; b += 128) {
      const uint k = key(scores[b]);
#ifdef QSA_REPLICATE
      if ((k & mask) == prefix) atomic_inc(&histogram[buffer][(lane & (COPIES - 1)) * 256 + ((k >> shift) & 255u)]);
#else
      if ((k & mask) == prefix) atomic_inc(&histogram[buffer][(k >> shift) & 255u]);
#endif
    }
    barrier(CLK_LOCAL_MEM_FENCE);
#ifdef QSA_REPLICATE
    for (uint r = 1; r < COPIES; ++r) {
      histogram[buffer][lane] += histogram[buffer][r * 256 + lane];
      histogram[buffer][lane + 128] += histogram[buffer][r * 256 + lane + 128];
    }
    barrier(CLK_LOCAL_MEM_FENCE);
#endif
#ifdef QSA_PARALLEL_RANK
    // Scan descending pairs of adjacent bins. Only the pair crossing the target rank publishes.
    const uint digit = 255 - 2 * lane;
    const uint high = histogram[buffer][digit], both = high + histogram[buffer][digit - 1];
    uint total;
    const uint above = scan(both, ranks, &total);
    if (above < remaining && remaining <= above + both) {
      const bool lower = remaining > above + high;
      found[0] = digit - (uint)lower;
      found[1] = remaining - above - (lower ? high : 0u);
    }
#else
    // From the top digit down, the digit at which the count reaches `remaining`; the keys above it are kept.
    if (lane == 0) {
      uint digit = 255, above = 0;
      while (above + histogram[buffer][digit] < remaining) above += histogram[buffer][digit--];
      found[0] = digit;
      found[1] = remaining - above;
    }
#endif
    barrier(CLK_LOCAL_MEM_FENCE);
    // The winning lane rewrites found only after the next pass's first barrier, which every work-item reaches after these
    // reads, so the pass needs no closing barrier.
    prefix |= found[0] << shift;
    mask |= 255u << shift;
    remaining = found[1];
  }
  // prefix is the blocks-th largest key; `remaining` of the keys equal to it are kept, the first in block order.
  // One scan per 128 blocks counts both kinds, the keys above prefix in the high half and the keys equal to it in
  // the low (at most 128 each). The chunk can keep `room` more equal keys: its first ones in block order.
  uint taken = 0, equal = 0;
  #pragma nounroll
  for (uint first = 0; first < visible; first += 128) {
    const uint b = first + lane;
    const uint k = b < visible ? key(scores[b]) : 0u;
    const bool above = b < visible && k > prefix, same = b < visible && k == prefix;
    uint count;
    const uint before = scan((above ? 0x10000u : 0u) | (same ? 1u : 0u), sums[(first >> 7) & 1], &count);
    const uint room = equal < remaining ? remaining - equal : 0u, equal_before = before & 0xffffu;
    if (above || (same && equal_before < room)) {
      const uint at = taken + (before >> 16) + min(equal_before, room);
      for (uint m = 0; m < POOL; ++m) cells[1 + at * POOL + m] = b * POOL + m;
    }
    taken += (count >> 16) + min(count & 0xffffu, room);
    equal += count & 0xffffu;
  }
  // The unfinished tail, at most three positions.
  const uint tail = visible * POOL;
  if (tail + lane <= position) cells[1 + blocks * POOL + lane] = tail + lane;
  if (lane == 0) cells[0] = blocks * POOL + position + 1 - tail;
}

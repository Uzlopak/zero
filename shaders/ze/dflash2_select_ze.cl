// DFlash 2's candidate walk in the parallel form: for each row p and each state s (the previous row's candidate s, or the
// anchor for row 0) the pair scores score[p][k] + sum_r pred[prev][r] * gate[p][r] * succ[id[p][k]][r] are formed
// together, every (row, state) picks its best candidate by itself (the first of equal scores), one item then follows the
// picks from the anchor, and each walked row emits its pick and its softmax share. One group of 128; 16 candidates,
// rank 256, rows <= 8, codebooks BF16 [vocab][256].
#define TOP 16
#define RANK 256
#define ROWS 8
inline float widen(ushort bits) { return as_float((uint)bits << 16); }
__attribute__((intel_reqd_sub_group_size(8), reqd_work_group_size(128, 1, 1)))
kernel void dflash2_select_ze(global const uint* ids, global const float* scores, global const float* gates,
                              global const ushort* pred, global const ushort* succ, global const uint* anchor,
                              global uint* out_ids, global float* out_conf, uint rows, global const float* draws) {
  const uint lane = get_local_id(0);
  local float total[ROWS * TOP * TOP];   // [row][state][candidate]
  local uchar picks[ROWS * TOP];
  local uchar walked[ROWS];
  // Row 0 has one state (the anchor); later rows have one per candidate of the row before.
  for (uint item = lane; item < rows * TOP * TOP; item += 128) {
    const uint p = item / (TOP * TOP), s = (item / TOP) % TOP, k = item % TOP;
    if (p == 0 && s > 0) continue;
    const uint previous = p == 0 ? anchor[0] : ids[(p - 1) * TOP + s];
    global const ushort* a = pred + (ulong)previous * RANK;
    global const ushort* b = succ + (ulong)ids[p * TOP + k] * RANK;
    global const float* gate = gates + p * RANK;
    float pair = 0.0f;
    for (uint r = 0; r < RANK; ++r) pair += widen(a[r]) * gate[r] * widen(b[r]);
    total[item] = scores[p * TOP + k] + pair;
  }
  barrier(CLK_LOCAL_MEM_FENCE);
  for (uint item = lane; item < rows * TOP; item += 128) {
    const uint p = item / TOP, s = item % TOP;
    if (p == 0 && s > 0) continue;
    local const float* row = total + (p * TOP + s) * TOP;
    uint best = 0;
    for (uint k = 1; k < TOP; ++k)
      if (row[k] > row[best]) best = k;
    uint chosen = best;
    if (draws[p] >= 0.0f) {   // sampled: the first candidate whose running share passes the draw
      float denominator = 0.0f;
      for (uint k = 0; k < TOP; ++k) denominator += exp(row[k] - row[best]);
      const float target = draws[p] * denominator;
      float running = 0.0f;
      chosen = TOP - 1;
      for (uint k = 0; k < TOP; ++k) {
        running += exp(row[k] - row[best]);
        if (running > target) { chosen = k; break; }
      }
    }
    picks[item] = (uchar)chosen;
  }
  barrier(CLK_LOCAL_MEM_FENCE);
  if (lane == 0) {
    uint state = 0;
    for (uint p = 0; p < rows; ++p) {
      walked[p] = (uchar)state;
      state = picks[p * TOP + state];
    }
  }
  barrier(CLK_LOCAL_MEM_FENCE);
  if (lane < rows) {
    const uint p = lane, s = walked[p], chosen = picks[p * TOP + s];
    local const float* row = total + (p * TOP + s) * TOP;
    uint best = 0;
    for (uint k = 1; k < TOP; ++k)
      if (row[k] > row[best]) best = k;
    float denominator = 0.0f;
    for (uint k = 0; k < TOP; ++k) denominator += exp(row[k] - row[best]);
    out_ids[p] = ids[p * TOP + chosen];
    out_conf[p] = exp(row[chosen] - row[best]) / denominator;
  }
}

// Draft stopping, as --spec-draft-p-min and --spec-draft-n-min in llama.cpp (port of shaders/qwen35_draft_gate.comp).
// mode 0 partial: sums exp(logit - best logit) over a tile of 1024 rows (one workgroup of 128 per tile). A row takes its exact logit where
//   finite and its screen score otherwise. The sum is reduced as Vulkan does at logical subgroup 16, then the eight subgroup sums in order.
// mode 1 decide: draft `draft` (from 1) is kept while every probability reached p_min; otherwise the next step's launch arguments become zero:
//   arguments[slot] = stopped == 0 ? grids[slot] : 0 for each of the 64 gate slots (a slot is a 16-byte {x, y, z, unused}, see ZeGate).
// mode 2 finish: drops drafts fewer than n_min and writes the checked row count, step[1] = ids[1] = kept + 1.
// state = Qwen35DraftGate {count, stopped, p_min, n_min, probability[8]}.
#pragma OPENCL FP_CONTRACT OFF
float sum16(float v) {
  float a[16];
  for (uint l = 0; l < 16; ++l) a[l] = intel_sub_group_shuffle(v, l);
  const float low = ((a[0] + a[1]) + (a[2] + a[3])) + ((a[4] + a[5]) + (a[6] + a[7]));
  return low + (((a[8] + a[9]) + (a[10] + a[11])) + ((a[12] + a[13]) + (a[14] + a[15])));
}
__attribute__((intel_reqd_sub_group_size(16), reqd_work_group_size(128, 1, 1)))
kernel void draft_gate(global const float* screen, global const float* exact, global const int* best, global float* partials,
                       global uint* state, global uint* arguments, global const uint* grids, global uint* step, global uint* ids,
                       uint draft, uint n, uint mode) {
  const uint lane = get_local_id(0);
  local float subgroup_total[8];
  if (mode == 0) {
    const uint tile = get_group_id(0), first = tile * 1024;
    const int pick = best[0];
    const float peak = pick < 0 ? 0.0f : exact[pick];
    float sum = 0.0f;
    #pragma nounroll
    for (uint row = first + lane; row < min(first + 1024, n); row += 128) {
      float value = exact[row];
      if (isinf(value) && value < 0.0f) value = screen[row];
      sum += native_exp2((value - peak) * 1.44269504f);
    }
    sum = sum16(sum);
    if (get_sub_group_local_id() == 0) subgroup_total[get_sub_group_id()] = sum;
    barrier(CLK_LOCAL_MEM_FENCE);
    if (lane != 0) return;
    float total = 0.0f;
    for (uint s = 0; s < get_num_sub_groups(); ++s) total += subgroup_total[s];
    partials[tile] = total;
  } else if (mode == 1) {
    if (lane != 0) return;
    if (draft == 1) { state[0] = 0; state[1] = 0; }
    if (state[1] == 0) {
      float total = 0.0f;
      #pragma nounroll
      for (uint t = 0; t < (n + 1023) / 1024; ++t) total += partials[t];
      // A NaN or empty distribution fails the comparison and stops.
      const float p = native_recip(total);
      state[4 + draft - 1] = as_uint(p);
      if (best[0] >= 0 && p >= as_float(state[2])) state[0] = draft;
      else state[1] = 1;
    }
    #pragma nounroll
    for (uint slot = 0; slot < 64; ++slot)
      for (uint c = 0; c < 3; ++c) arguments[4 * slot + c] = state[1] == 0 ? grids[4 * slot + c] : 0u;
  } else if (lane == 0) {
    const uint kept = state[0] >= state[3] ? state[0] : 0u;
    step[1] = kept + 1;  // the pending token and the kept drafts
    ids[1] = kept + 1;
  }
}

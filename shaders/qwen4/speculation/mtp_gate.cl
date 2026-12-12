// Qwen4's draft-length rule on the GPU, granit's (basalt include/basalt/core/draft_cum.hpp). The host side and the
// state layout are in src/qwen4/speculation/qwen4_draft_rule.hpp, the recording in src/qwen4/speculation/qwen4_ze_draft_gate.cpp. Runs after each draft of
// an MTP chain.
// mode 0 partial: one workgroup of 128 per tile of 1024 rows sums exp(v - peak) over the tile. v is a row's exact
//   logit where finite and its screen score where the logit is -inf (not rescored); peak is the draft's exact logit
//   (row best[0]), so the sum is the softmax's denominator relative to the draft's own term.
// mode 1 decide: one workgroup. Draft `draft` (from 0) has probability p = 1 / (sum of the partials). It stays while
//   the product over i <= draft of acceptance(p_i) reaches state.threshold, and the chain goes on only while it
//   stays: the next draft's launch arguments become its grids, or zero (64 slots of 16 bytes {x, y, z, unused}, see
//   ZeGate). Once a draft goes the chain is stopped, and the later decisions keep the state and clear their
//   arguments.
// state = Qwen4DraftGate {kept, stopped, threshold, unused, probability[4], rate[8]}, as 32-bit words.
#pragma OPENCL FP_CONTRACT OFF
// The acceptance rate of a draft of probability p: granit's bins (qwen4_draft_bin), the host's rates per bin
// (state.rate); NaN is never accepted.
float acceptance(float p, global const uint* state) {
  if (isnan(p)) return 0.0f;
  const uint bin = p < 0.30f ? 0 : p < 0.50f ? 1 : p < 0.70f ? 2 : p < 0.80f ? 3
                 : p < 0.90f ? 4 : p < 0.95f ? 5 : p < 0.99f ? 6 : 7;
  return as_float(state[8 + bin]);
}
__attribute__((intel_reqd_sub_group_size(8), reqd_work_group_size(128, 1, 1)))
kernel void mtp_gate(global const float* screen, global const float* exact, global const int* best,
                     global float* partials, global uint* state, global uint* arguments, global const uint* grids,
                     uint draft, uint n, uint mode) {
  const uint lane = get_local_id(0);
  local float totals[16];
  local uint stopped;
  float sum = 0.0f;
  if (mode == 0) {
    const uint first = get_group_id(0) * 1024;
    const int pick = best[0];
    const float peak = pick < 0 ? 0.0f : exact[pick];
    for (uint row = first + lane; row < min(first + 1024, n); row += 128) {
      float v = exact[row];
      if (isinf(v) && v < 0.0f) v = screen[row];
      sum += native_exp2((v - peak) * 1.44269504f);
    }
  } else {
    for (uint t = lane; t < (n + 1023) / 1024; t += 128) sum += partials[t];
  }
  // Eight lanes, then the sixteen subgroups in order.
  sum = sub_group_reduce_add(sum);
  if (get_sub_group_local_id() == 0) totals[get_sub_group_id()] = sum;
  barrier(CLK_LOCAL_MEM_FENCE);
  if (lane == 0) {
    float total = 0.0f;
    for (uint s = 0; s < 16; ++s) total += totals[s];
    if (mode == 0) {
      partials[get_group_id(0)] = total;
    } else {
      if (draft == 0) { state[0] = 0; state[1] = 0; }
      if (state[1] == 0) {
        const float p = 1.0f / total;
        state[4 + draft] = as_uint(p);
        float chance = 1.0f;
        for (uint i = 0; i <= draft; ++i) chance = chance * acceptance(as_float(state[4 + i]), state);
        if (best[0] >= 0 && chance >= as_float(state[2])) state[0] = draft + 1;
        else state[1] = 1;
      }
      stopped = state[1];
    }
  }
  if (mode == 0) return;  // uniform: a kernel argument
  barrier(CLK_LOCAL_MEM_FENCE);
  if (lane < 64)
    for (uint c = 0; c < 3; ++c) arguments[4 * lane + c] = stopped ? 0u : grids[4 * lane + c];
}

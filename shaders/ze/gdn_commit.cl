// Applies the first step.tokens updates of a deferred delta-rule run: state = state * decay + delta * k
// (port of shaders/qwen35_gdn_commit.comp). Grid (128 / 8, value heads), 128 work-items per group at logical subgroup 16:
// every subgroup owns one state row (group x * 8 + subgroup id) and each lane eight columns lane + 16 * p of the 128-wide row.
// Lowered as Vulkan does: exp(x) = exp2(x * log2 e), log(x) = log2(x) * ln 2. step = {position, tokens, epsilon, rope_base}.
__attribute__((intel_reqd_sub_group_size(16), reqd_work_group_size(128, 1, 1)))
kernel void gdn_commit(global const float* x, global const float* dt, global const float* a, global float* state,
                       global const float* alpha, global const float* deltas, global const uint* step, uint heads, uint key_heads) {
  const uint head = get_group_id(1), row = get_group_id(0) * 8 + get_sub_group_id(), lane = get_sub_group_local_id();
  const uint channels = (2 * key_heads + heads) * 128, key = (head % key_heads) * 128, tokens = step[1];
  const uint base = (head * 128 + row) * 128 + lane;
  float s[8];
  for (uint p = 0; p < 8; ++p) s[p] = state[base + p * 16];
  #pragma nounroll
  for (uint t = 0; t < tokens; ++t) {
    const float biased = alpha[t * heads + head] + dt[head];
    const float softplus = biased > 20.0f ? biased : native_log2(1.0f + native_exp2(biased * 1.44269504f)) * 0.693147182f;
    const float decay = native_exp2((softplus * 1.44269504f) * a[head]), delta = deltas[(t * heads + head) * 128 + row];
    const uint k_at = t * channels + key + key_heads * 128 + lane;
    #pragma nounroll
    for (uint p = 0; p < 8; ++p) s[p] = s[p] * decay + x[k_at + p * 16] * delta;
  }
  for (uint p = 0; p < 8; ++p) state[base + p * 16] = s[p];
}

// ze-options:
// Stateful addressing: every buffer this kernel touches is under 4 GB, and 32-bit surface offsets make its loads cheaper.
// BF16 residual split of an activation matrix (port of shaders/dense_input_pack.comp): one 128-work-item group per token.
// Output words: m row flags, then three planes of m * k / 2 words, each word two bf16 (element 2c in the low half). The planes hold the
// three non-overlapping BF16 mantissa slices of each FP32 input; a pair whose slices do not rebuild the input bit for bit (subnormals, signed
// zero) is written as zeros and flags its row, which the FP32 fallback projection then recomputes. Rows past step[1] are zero.
#pragma OPENCL FP_CONTRACT OFF
// One float: its three slices (high, middle, low as 16-bit patterns) and whether they rebuild it exactly.
uint3 split(float value, bool* bad) {
  const uint high = as_uint(value) >> 16;
  const float h = as_float(high << 16);
  const float remainder = value - h;
  const uint middle = as_uint(remainder) >> 16;
  const float m = as_float(middle << 16);
  const float tail = remainder - m;
  const uint low = as_uint(tail) >> 16;
  const float restored = h + (m + as_float(low << 16));
  *bad = as_uint(value) != as_uint(restored);
  return (uint3)(high, middle, low);
}
__attribute__((intel_reqd_sub_group_size(16), reqd_work_group_size(128, 1, 1)))
kernel void dense_pack(global const float2* x, global uint* words, global const uint* step, uint m, uint k) {
  local uint flag;
  const uint token = get_group_id(0), lane = get_local_id(0);
  if (token >= m) return;
  if (lane == 0) flag = 0;
  barrier(CLK_LOCAL_MEM_FENCE);
  const uint plane = m * (k / 2), base = m + token * (k / 2);
  uint bad = 0;
  #pragma nounroll
  for (uint c = lane; c < k / 2; c += 128) {
    const float2 value = token < min(m, step[1]) ? x[token * (k / 2) + c] : (float2)(0.0f);
    bool first_bad, second_bad;
    const uint3 a = split(value.x, &first_bad), b = split(value.y, &second_bad);
    const bool loses = first_bad || second_bad;
    bad |= loses ? 1u : 0u;
    words[base + c] = loses ? 0u : (a.x | (b.x << 16));
    words[base + plane + c] = loses ? 0u : (a.y | (b.y << 16));
    words[base + 2 * plane + c] = loses ? 0u : (a.z | (b.z << 16));
  }
  if (bad) atomic_or(&flag, 1u);
  barrier(CLK_LOCAL_MEM_FENCE);
  if (lane == 0) words[token] = flag;
}

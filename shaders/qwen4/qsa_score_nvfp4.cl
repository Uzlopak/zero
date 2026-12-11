// ze-options:
// qsa_score for the NVFP4 cache mode: the pooled keys are one E4M3 byte per dimension (qsa_keys_nvfp4), 128 bytes a
// block, a quarter of qsa_score's traffic. Same mapping as qsa_score (read its comment): lane l holds the float4
// columns l, l + 8, l + 16, l + 24 of every head, and now reads the four bytes of each as one dword. A block's 128
// bytes are 32 dwords, and a SIMD8 block read of four dwords gives lane l the dwords l, l + 8, l + 16, l + 24: exactly
// its four columns, in one 128-byte read. The query rows hold E4M3 values already (stored as floats).
// Offsets are 32-bit element counts from the buffer starts, so stateful addressing reaches every access.
#pragma OPENCL EXTENSION cl_intel_subgroups : enable
#define HEADS 4
// The value of an E4M3 byte (see qsa_keys_nvfp4): its bits placed as a float's, scaled by 2^120. The NaN codes
// (0x7F, 0xFF) never reach a key a finite input made; they decode to NaN, which scores 0 through fmax.
float e4m3_value(uint byte) {
  const float value = as_float((byte & 0x7Fu) << 20) * 0x1p120f;
  return (byte & 0x7Fu) == 0x7Fu ? NAN : (byte & 0x80u ? -value : value);
}
float4 e4m3_value4(uint bytes) {
  return (float4)(e4m3_value(bytes), e4m3_value(bytes >> 8), e4m3_value(bytes >> 16), e4m3_value(bytes >> 24));
}
__attribute__((intel_reqd_sub_group_size(8), reqd_work_group_size(128, 1, 1)))
kernel void qsa_score_nvfp4(global const float4* q, global const uint* pooled, global float* scores,
                      global const uint* steps, uint blocks, uint stride) {
  const uint token = get_group_id(2), lane = get_sub_group_local_id();
  const uint visible = (steps[token * 4] + 1) / 4;
  if (visible <= blocks) return;
  const uint query_at = token * HEADS * 32, scores_at = token * stride;
  float4 query[HEADS * 4];
  #pragma unroll
  for (uint h = 0; h < HEADS; ++h)
    #pragma unroll
    for (uint c = 0; c < 4; ++c) query[h * 4 + c] = q[query_at + h * 32 + c * 8 + lane];
  #pragma nounroll
  for (uint b = get_group_id(0) * 16 + get_sub_group_id(); b < visible; b += get_num_groups(0) * 16) {
    float part[HEADS] = {0.0f, 0.0f, 0.0f, 0.0f};
    const uint4 bytes = intel_sub_group_block_read4(pooled + b * 32);
    const float4 keys[4] = {e4m3_value4(bytes.x), e4m3_value4(bytes.y), e4m3_value4(bytes.z), e4m3_value4(bytes.w)};
    #pragma unroll
    for (uint c = 0; c < 4; ++c) {
      #pragma unroll
      for (uint h = 0; h < HEADS; ++h) part[h] += dot(keys[c], query[h * 4 + c]);
    }
    float score = 0.0f;
    #pragma unroll
    for (uint h = 0; h < HEADS; ++h) score += fmax(sub_group_reduce_add(part[h]), 0.0f);
    if (lane == 0) scores[scores_at + b] = score;
  }
}

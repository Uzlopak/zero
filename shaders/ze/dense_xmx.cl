// ze-options:
// Stateful addressing: every buffer this kernel touches is under 4 GB, and 32-bit surface offsets make its loads cheaper.
// BF16-split Q8_0 projection on the matrix engine (port of shaders/dense_prefill_xmx.comp). dense_pack's three BF16 planes carry each FP32
// activation exactly; the Q8 weights are exact BF16 operands. Per panel of 16 K elements and per tile of 8 tokens, the three planes (smallest
// first) each go through one dpas into a zero accumulator and are added in that order, then sum = fma(value, block scale, sum).
// One subgroup of 8 owns 16 output rows (two column tiles, lane = row of a tile, the dpas column) and 16 tokens (two tiles of 8); both
// column tiles reuse each A tile (the Vulkan kernel's 8-column tiles reload it), 8 subgroups per group = 128 rows;
// grid (ceil(m / 16), ceil(n / 128)). Flagged tokens (dense_pack's row flags) are not written: dense_fallback computes them.
// Weights: n rows of k int8 in 16-byte panels, one half scale per 32-byte block. step[1] = live tokens.
#pragma OPENCL EXTENSION cl_intel_subgroup_matrix_multiply_accumulate : enable
#pragma OPENCL FP_CONTRACT OFF

#define TT 2

#define CT 2
int8 weight_tile(global const uint4* weights, global const uint* scales, uint row, uint n, uint panel, uint panels, float* scale_out) {
  *scale_out = 0.0f;
  if (row >= n) return (int8)(0);
  const uint index = row * panels + panel, block = index / 2;
  *scale_out = vload_half2(0, (global const half*)(scales + block / 2))[block & 1];
  const uint4 bits = weights[index];
  uint packed[8];
  #pragma unroll
  for (uint j = 0; j < 8; ++j) {
    const uint word = bits[j / 2], shift = (j % 2) * 16;
    const float lo = (float)((int)(word << (24 - shift)) >> 24), hi = (float)((int)(word << (16 - shift)) >> 24);
    packed[j] = (as_uint(lo) >> 16) | (as_uint(hi) & 0xFFFF0000u);
  }
  return (int8)(packed[0], packed[1], packed[2], packed[3], packed[4], packed[5], packed[6], packed[7]);
}
__attribute__((intel_reqd_sub_group_size(8), reqd_work_group_size(64, 1, 1)))
kernel void dense_xmx(global const uint* words, global const uint4* weights, global const uint* scales, global float* y,
                      global const uint* step, uint m, uint k, uint n) {
  const uint first = get_group_id(1) * (64 * CT) + get_sub_group_id() * (8 * CT), lane = get_sub_group_local_id();
  const uint token = get_group_id(0) * (8 * TT), live = min(m, step[1]);
  if (first >= n || token >= live) return;
  const uint plane = m * (k / 2), panels = k / 16;
  float8 sums[CT][TT];
  #pragma unroll
  for (uint c = 0; c < CT; ++c)
    #pragma unroll
    for (uint s = 0; s < TT; ++s) sums[c][s] = (float8)(0.0f);
  #pragma nounroll
  for (uint panel = 0; panel < panels; ++panel) {
    int8 b[CT];
    float scale[CT];
    #pragma unroll
    for (uint c = 0; c < CT; ++c) b[c] = weight_tile(weights, scales, first + c * 8 + lane, n, panel, panels, &scale[c]);
    #pragma unroll
    for (uint s = 0; s < TT; ++s) {
      float8 value[CT];
      #pragma unroll
      for (uint c = 0; c < CT; ++c) value[c] = (float8)(0.0f);
      #pragma unroll
      for (uint component = 0; component < 3; ++component) {
        const uint part = 2 - component;
        const global uint* rows = words + m + part * plane + (token + s * 8) * (k / 2) + panel * 8 + lane;
        const int8 a = (int8)(rows[0], rows[k / 2], rows[2 * (k / 2)], rows[3 * (k / 2)], rows[4 * (k / 2)], rows[5 * (k / 2)],
                              rows[6 * (k / 2)], rows[7 * (k / 2)]);
        #pragma unroll
        for (uint c = 0; c < CT; ++c) value[c] += intel_sub_group_bf16_bf16_matrix_mad_k16(a, b[c], (float8)(0.0f));
      }
      #pragma unroll
      for (uint c = 0; c < CT; ++c) sums[c][s] = fma(value[c], (float8)(scale[c]), sums[c][s]);
    }
  }
  const uint count = min(8u * TT, live - token);
  #pragma unroll
  for (uint c = 0; c < CT; ++c)
    #pragma unroll
    for (uint t = 0; t < 8 * TT; ++t)
      if (first + c * 8 + lane < n && t < count && words[token + t] == 0) y[(token + t) * n + first + c * 8 + lane] = sums[c][t / 8][t % 8];
}

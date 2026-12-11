// ze-options:
// Stateful addressing: every buffer this kernel touches is under 4 GB, and 32-bit surface offsets make its loads much cheaper.
// Int8 matmul on the matrix engine (port of shaders/qwen35_q8_xmx.comp). Packed activations: scales [block][token] as float
// bits, then int8 rows of k bytes per token. Weights: n rows of k int8; per row one half pair per two 32-byte blocks.
// y[token][row] = sum over blocks of int8_dot * (token scale * weight scale), accumulated in float with fma (the Vulkan
// kernel's arithmetic, so results are bit-identical).
// One subgroup of 8 owns 16 weight rows (two column tiles, lane = output column) and 16 tokens (two token tiles of 8): the
// matrix engine computes C[token i][column lane] = A (8 tokens x 32 bytes) * B (32 bytes x 8 columns) exactly in integers.
// Each A tile is loaded once and used by both column tiles (the Vulkan kernel's 8-column tiles reload it), which halves the
// loads per matrix multiply. 64 work-items per group = 8 subgroups = 128 rows; grid (token tiles of 16, n / 128).
// Activations are tiled: [token tile of 8][block][word][token % 8] (q8_pack flag 4). shaders/qwen4/dense/q8_xmx/ holds the hand-written
// software-pipelined assembly of this kernel; this file is its OpenCL C baseline with the same arithmetic.
// step = {position, tokens, epsilon, rope_base}.
#pragma OPENCL EXTENSION cl_intel_subgroup_matrix_multiply_accumulate : enable
#define CT 2  // column tiles per subgroup
#define TT 2  // token tiles per subgroup
__attribute__((intel_reqd_sub_group_size(8), reqd_work_group_size(64, 1, 1)))
kernel void q8_xmx(global const uint* words, global const uint* weights, global const uint* scales, global float* y,
                   global const uint* step, uint m, uint k, uint n) {
  const uint first = get_group_id(1) * (64 * CT) + get_sub_group_id() * (8 * CT), lane = get_sub_group_local_id();
  const uint token = get_group_id(0) * (8 * TT), live = min(m, step[1]), blocks = k / 32;
  if (first >= n || token >= live) return;
  float sums[CT * TT * 8];
  #pragma unroll
  for (uint i = 0; i < CT * TT * 8; ++i) sums[i] = 0.0f;
  #pragma nounroll
  for (uint g = 0; g < blocks; g += 2) {
    float2 pair[CT];
    #pragma unroll
    for (uint c = 0; c < CT; ++c)
      if (first + c * 8 < n) pair[c] = vload_half2(((first + c * 8 + lane) * blocks + g) / 2, (global const half*)scales);
    #pragma unroll
    for (uint u = 0; u < 2; ++u) {
      int8 b[CT];
      #pragma unroll
      for (uint c = 0; c < CT; ++c)
        if (first + c * 8 < n) b[c] = as_int8(vload8(0, weights + ((first + c * 8 + lane) * k + (g + u) * 32) / 4));
      #pragma unroll
      for (uint t = 0; t < TT; ++t) {
        const uint base = token + t * 8;
        if (base >= m) continue;
        // A is distributed by k: component r of lane l is word l (bytes 4l..4l+3) of the row of token base + r. The pack stores tiles of 8 tokens
        // as [token tile][block][word][token % 8], so a lane reads its eight components with one 32-byte load.
        const int8 a = as_int8(vload8(0, words + m * blocks + (((base / 8) * blocks + g + u) * 8 + lane) * 8));
        float scale[8];
        #pragma unroll
        for (uint i = 0; i < 8; ++i) scale[i] = as_float(words[(g + u) * m + base + i]);
        #pragma unroll
        for (uint c = 0; c < CT; ++c) {
          if (first + c * 8 >= n) continue;
          const float weight = u == 0 ? pair[c].x : pair[c].y;
          const int8 product = intel_sub_group_i8_i8_matrix_mad_k32(a, b[c], (int8)(0));
          int p[8];
          vstore8(product, 0, p);
          #pragma unroll
          for (uint i = 0; i < 8; ++i) sums[(c * TT + t) * 8 + i] = fma((float)p[i], scale[i] * weight, sums[(c * TT + t) * 8 + i]);
        }
      }
    }
  }
  #pragma unroll
  for (uint c = 0; c < CT; ++c)
    #pragma unroll
    for (uint t = 0; t < TT; ++t)
      #pragma unroll
      for (uint i = 0; i < 8; ++i)
        if (token + t * 8 + i < live && first + c * 8 < n) y[(token + t * 8 + i) * n + first + c * 8 + lane] = sums[(c * TT + t) * 8 + i];
}

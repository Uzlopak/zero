// Int8 matmul on the matrix engine (port of shaders/qwen35_q8_xmx.comp). Packed activations: scales [block][token] as float
// bits, then int8 rows of k bytes per token. Weights: n rows of k int8; per row one half pair per two 32-byte blocks.
// y[token][row] = sum over blocks of int8_dot * (token scale * weight scale), accumulated in float with fma.
// One subgroup of 8 handles 8 weight rows (lane = output column) and two tiles of 8 tokens: the matrix engine computes
// C[token i][column lane] = A (8 tokens x 32 bytes) * B (32 bytes x 8 columns) in integers, exact. 64 work-items per group =
// 8 subgroups = 64 rows; grid (token tiles of 16, n / 64). step = {position, tokens, epsilon, rope_base}.
#pragma OPENCL EXTENSION cl_intel_subgroup_matrix_multiply_accumulate : enable
__attribute__((intel_reqd_sub_group_size(8), reqd_work_group_size(64, 1, 1)))
kernel void q8_xmx(global const uint* words, global const uint* weights, global const uint* scales, global float* y,
                   global const uint* step, uint m, uint k, uint n) {
  const uint first = get_group_id(1) * 64 + get_sub_group_id() * 8, lane = get_sub_group_local_id(), row = first + lane;
  const uint token = get_group_id(0) * 16, live = min(m, step[1]), blocks = k / 32;
  if (first >= n || token >= live) return;
  float sums[16];
  #pragma unroll
  for (uint i = 0; i < 16; ++i) sums[i] = 0.0f;
  #pragma nounroll
  for (uint g = 0; g < blocks; g += 2) {
    const float2 pair = vload_half2((row * blocks + g) / 2, (global const half*)scales);
    #pragma unroll
    for (uint u = 0; u < 2; ++u) {
      const int8 b = as_int8(vload8(0, weights + ((first + lane) * k + (g + u) * 32) / 4));
      const float weight = u == 0 ? pair.x : pair.y;
      #pragma unroll
      for (uint t = 0; t < 2; ++t) {
        const uint base = token + t * 8;
        if (base >= m) continue;
        // A is distributed by k: component r of lane l is word l (bytes 4l..4l+3) of the row of token base + r.
        const global uint* rows = words + m * blocks + base * (k / 4) + (g + u) * 8 + lane;
        const int8 a = (int8)(rows[0], rows[k / 4], rows[2 * (k / 4)], rows[3 * (k / 4)], rows[4 * (k / 4)], rows[5 * (k / 4)],
                              rows[6 * (k / 4)], rows[7 * (k / 4)]);
        const int8 product = intel_sub_group_i8_i8_matrix_mad_k32(a, b, (int8)(0));
        int p[8];
        vstore8(product, 0, p);
        #pragma unroll
        for (uint i = 0; i < 8; ++i)
          sums[t * 8 + i] = fma((float)p[i], as_float(words[(g + u) * m + base + i]) * weight, sums[t * 8 + i]);
      }
    }
  }
  #pragma unroll
  for (uint i = 0; i < 16; ++i)
    if (token + i < live) y[(token + i) * n + row] = sums[i];
}

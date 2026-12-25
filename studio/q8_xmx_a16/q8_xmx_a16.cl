// ze-options: -cl-intel-256-GRF-per-thread
// Arithmetic baseline for q8_xmx_a16. The handwritten SIMD8 kernel projects
// 16 tokens onto 32 rows per subgroup. The OpenCL baseline projects
// 16 tokens onto 16 rows. The high byte is signed and the low byte unsigned.
// Q8_0 scales are applied once per block after the exact integer dot.
// Weights and scales as pack_q8_tiles gives them: rows in tiles of eight, 128-byte weight pieces and 16-byte scale pieces by turns.
// q16_pack lays out scales [block][token] then 128 words per tile and block,
// with each plane in [token][channel group of four] order.
#pragma OPENCL EXTENSION cl_intel_subgroups : enable
#pragma OPENCL EXTENSION cl_intel_subgroup_matrix_multiply_accumulate : enable
#define CT 2  // column tiles per subgroup
#define TT 2  // token tiles per subgroup
__attribute__((intel_reqd_sub_group_size(8), reqd_work_group_size(64, 1, 1)))
kernel void q8_xmx_a16(global const uint* words, global const uint* weights, global const uint* scales, global float* y,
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
      if (first + c * 8 < n) pair[c] = vload_half2(((first + c * 8) * blocks + g / 8 * 64 + lane * 8 + g % 8) / 2, (global const half*)scales);
    #pragma unroll
    for (uint u = 0; u < 2; ++u) {
      int8 b[CT];
      #pragma unroll
      for (uint c = 0; c < CT; ++c)
        if (first + c * 8 < n) b[c] = as_int8(vload8(0, weights + ((first + c * 8) * k + (g + u) / 4 * 1024 + lane * 128 + (g + u) % 4 * 32) / 4));
      #pragma unroll
      for (uint t = 0; t < TT; ++t) {
        const uint base = token + t * 8;
        if (base >= m) continue;
        global const uint* tile = words + m * blocks + ((base / 8) * blocks + g + u) * 128;
        const int8 high = as_int8(intel_sub_group_block_read8(tile));
        const uint8 low = intel_sub_group_block_read8(tile + 64);
        float scale[8];
        #pragma unroll
        for (uint i = 0; i < 8; ++i) scale[i] = as_float(words[(g + u) * m + base + i]);
        #pragma unroll
        for (uint c = 0; c < CT; ++c) {
          if (first + c * 8 >= n) continue;
          const float weight = u == 0 ? pair[c].x : pair[c].y;
          const int8 upper = intel_sub_group_i8_i8_matrix_mad_k32(high, b[c], (int8)(0));
          const int8 product = intel_sub_group_u8_i8_matrix_mad_k32(low, b[c], upper * 256);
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

// ze-options: -cl-intel-256-GRF-per-thread
// dit_gemm for Q8_0 weights (tile_q8): y[token][row] = W x with INT16 activations (dit_pack). A weight is d * q,
// so a 32-column dot is exact in the integers: d times the two s8 passes, high bytes times 256 plus low bytes.
// Grid (ceil(m / 64), n / 16), one subgroup of 8: lane = row, eight token tiles by two row tiles. Stateful
// addressing.
#pragma OPENCL EXTENSION cl_intel_subgroup_matrix_multiply_accumulate : enable
#pragma OPENCL EXTENSION cl_intel_subgroups : enable
#define TT 8
#define CT 2

__attribute__((intel_reqd_sub_group_size(8), reqd_work_group_size(8, 1, 1)))
kernel void text_gemm(global const uint* restrict words, global const uint* restrict weights, global float* restrict y,
                      uint m, uint k, uint n) {
  const uint token0 = get_group_id(0) * (TT * 8), row0 = get_group_id(1) * (CT * 8);
  const uint groups = k / 32, m16 = (m + 15) / 16 * 16;
  global const uint* planes = words + (size_t)2 * m16 * groups;
  float8 acc[CT][TT];
  #pragma unroll
  for (uint c = 0; c < CT; ++c)
    #pragma unroll
    for (uint t = 0; t < TT; ++t) acc[c][t] = (float8)(0.0f);
  for (uint g = 0; g < groups; ++g) {
    int8 b[CT];
    float step[CT];
    #pragma unroll
    for (uint c = 0; c < CT; ++c) {
      global const uint* tile = weights + ((size_t)(row0 / 8 + c) * groups + g) * 72;
      step[c] = as_float(intel_sub_group_block_read(tile));
      b[c] = as_int8(intel_sub_group_block_read8(tile + 8));
    }
    #pragma unroll
    for (uint t = 0; t < TT; ++t) {
      const uint base = token0 + t * 8;
      if (base >= m) break;
      global const uint* a = planes + ((size_t)(base / 8) * groups + g) * 128;
      const int8 high = as_int8(intel_sub_group_block_read8(a));
      const uint8 lows = intel_sub_group_block_read8(a + 64);
      const float8 scale = vload8(0, (global const float*)words + (size_t)g * m16 + base);
      #pragma unroll
      for (uint c = 0; c < CT; ++c) {
        const int8 upper = intel_sub_group_i8_i8_matrix_mad_k32(high, b[c], (int8)(0));
        const int8 dot = intel_sub_group_u8_i8_matrix_mad_k32(lows, b[c], upper * 256);
        acc[c][t] += scale * (convert_float8(dot) * step[c]);
      }
    }
  }
  #pragma unroll
  for (uint c = 0; c < CT; ++c)
    #pragma unroll
    for (uint t = 0; t < TT; ++t) {
      float values[8];
      vstore8(acc[c][t], 0, values);
      #pragma unroll
      for (uint i = 0; i < 8; ++i)
        if (token0 + t * 8 + i < m && row0 + c * 8 < n)
          intel_sub_group_block_write((global uint*)(y + (size_t)(token0 + t * 8 + i) * n + row0 + c * 8), as_uint(values[i]));
    }
}

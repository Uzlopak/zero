// ze-options: -cl-intel-256-GRF-per-thread
// y[token][row] = sum over columns of W[row][column] * x[token][column] for tiled Q4_K or Q5_K weights
// (dit_tiles.hpp) and INT16 activations (dit_pack), on the matrix engine. A weight is d * scale * q - dmin * min
// per 32 columns, so a 32-column dot is exact in the integers: d * scale times the two s8 passes (high bytes
// times 256 plus low bytes), less dmin * min times the activations' sum.
// Grid (ceil(m / 64), n / 16), one subgroup of 8: lane = row, eight token tiles by two row tiles. n is a
// multiple of 16 and k of 256. Stateful addressing.
#pragma OPENCL EXTENSION cl_intel_subgroup_matrix_multiply_accumulate : enable
#pragma OPENCL EXTENSION cl_khr_fp16 : enable
#pragma OPENCL EXTENSION cl_intel_subgroups : enable
#define TT 8  // token tiles
#define CT 2  // row tiles

__attribute__((intel_reqd_sub_group_size(8), reqd_work_group_size(8, 1, 1)))
kernel void dit_gemm(global const uint* restrict words, global const uint* restrict weights, global float* restrict y,
                     uint m, uint k, uint n, uint five) {
  const uint token0 = get_group_id(0) * (TT * 8), row0 = get_group_id(1) * (CT * 8), lane = get_sub_group_local_id();
  const uint blocks = k / 256, groups = k / 32, m16 = (m + 15) / 16 * 16;
  const uint dwords = five ? 44 : 36, low = five ? 12 : 4;
  global const uint* planes = words + (size_t)2 * m16 * groups;
  float8 acc[CT][TT];
  #pragma unroll
  for (uint c = 0; c < CT; ++c)
    #pragma unroll
    for (uint t = 0; t < TT; ++t) acc[c][t] = (float8)(0.0f);
  for (uint block = 0; block < blocks; ++block) {
    global const uint* tile[CT];
    uint4 header[CT];
    uint8 fifth[CT];
    #pragma unroll
    for (uint c = 0; c < CT; ++c) {
      tile[c] = weights + ((size_t)(row0 / 8 + c) * blocks + block) * dwords * 8;
      header[c] = intel_sub_group_block_read4(tile[c]);
      fifth[c] = five ? intel_sub_group_block_read8(tile[c] + 32) : (uint8)(0);
    }
    for (uint j = 0; j < 8; ++j) {
      int8 b[CT];
      float step[CT], floor_[CT];
      #pragma unroll
      for (uint c = 0; c < CT; ++c) {
        // Sub-blocks j and j ^ 1 share 32 bytes: the even one in the low nibbles.
        const uint8 nibbles = intel_sub_group_block_read8(tile[c] + (low + (j / 2) * 8) * 8);
        b[c] = as_int8(((nibbles >> (4 * (j & 1))) & 0x0F0F0F0Fu) | (((fifth[c] >> j) & 0x01010101u) << 4));
        // Scale and minimum of sub-block j: 6 bits of byte j of the first two words (j < 4), or a nibble of
        // byte j - 4 of the third word and the top two bits of the first two words' byte j - 4.
        const float2 d = convert_float2(as_half2(header[c].x));
        uint scale, minimum;
        if (j < 4) {
          scale = (header[c].y >> (8 * j)) & 63u;
          minimum = (header[c].z >> (8 * j)) & 63u;
        } else {
          const uint sh = 8 * (j - 4), byte = (header[c].w >> sh) & 255u;
          scale = (byte & 15u) | (((header[c].y >> sh) >> 6 & 3u) << 4);
          minimum = (byte >> 4) | (((header[c].z >> sh) >> 6 & 3u) << 4);
        }
        step[c] = d.x * (float)scale;
        floor_[c] = d.y * (float)minimum;
      }
      const uint g = block * 8 + j;
      #pragma unroll
      for (uint t = 0; t < TT; ++t) {
        const uint base = token0 + t * 8;
        if (base >= m) break;
        global const uint* a = planes + ((size_t)(base / 8) * groups + g) * 128;
        const int8 high = as_int8(intel_sub_group_block_read8(a));
        const uint8 lows = intel_sub_group_block_read8(a + 64);
        const float8 scale = vload8(0, (global const float*)words + (size_t)g * m16 + base);
        const float8 sum = vload8(0, (global const float*)words + (size_t)(groups + g) * m16 + base);
        #pragma unroll
        for (uint c = 0; c < CT; ++c) {
          const int8 upper = intel_sub_group_i8_i8_matrix_mad_k32(high, b[c], (int8)(0));
          const int8 dot = intel_sub_group_u8_i8_matrix_mad_k32(lows, b[c], upper * 256);
          // Lane = row, element = token.
          acc[c][t] += scale * (convert_float8(dot) * step[c] - sum * floor_[c]);
        }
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

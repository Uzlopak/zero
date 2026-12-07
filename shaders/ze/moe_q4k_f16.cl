// A batch's Q4_K expert down projections on the matrix engine, grouped by expert, as moe_iq4xs_f16:
// FP16 activations tiled per list (moe_tile_f16, of SiLU(gate) * up), y written at the entry's id.
// A value is q * (d * scale) - dmin * min per 32: the engine multiplies the 4-bit q exactly, and a second
// multiply by ones gives the activations' sum for the minimum. Each block's header is read once for its
// eight sub-blocks.
// Weights are interleaved in groups of eight rows (qwen4_ze_interleave_q4k), so a column tile is one
// group and each field is a block read. Per 256 values, n a multiple of 8: 32 words
// of nibbles per row; sub-blocks 2p and 2p+1 are the low and high nibbles of words 8p..8p+7.
#pragma OPENCL EXTENSION cl_intel_subgroup_matrix_multiply_accumulate : enable
#pragma OPENCL EXTENSION cl_intel_subgroups : enable
#pragma OPENCL EXTENSION cl_intel_subgroups_short : enable
#define CT 2
#pragma OPENCL EXTENSION cl_khr_fp16 : enable
#define PACK(word, b, w) { const uint low = (word) & 0x0F0F0F0Fu; vstore2(as_uint2(convert_half4(as_uchar4(low))), (w), b); }
__attribute__((intel_reqd_sub_group_size(8), reqd_work_group_size(64, 1, 1)))
kernel void moe_q4k_f16(global const uint* restrict words, global const uchar* restrict weights, global const uint* restrict counts,
                        global const uint* restrict order, global const uint* restrict starts, global float* restrict y, uint k,
                        uint n, uint capacity) {
  const uint expert = get_group_id(2), base = get_group_id(0) * 8, lane = get_sub_group_local_id();
  const uint first = get_group_id(1) * (64 * CT) + get_sub_group_id() * (8 * CT);
  const uint count = counts[expert];
  if (base >= count || first >= n) return;
  const uint live = min(count - base, 8u);
  uint ids[8];
  #pragma unroll
  for (uint i = 0; i < 8; ++i) ids[i] = order[(size_t)expert * capacity + base + min(i, live - 1)];
  // The group's tile: step g holds the A operands lo then hi, 128 dwords.
  global const uint* tile_at = words + ((size_t)starts[expert] + base) * (k / 2);
  float8 sums[CT];
  #pragma unroll
  for (uint c = 0; c < CT; ++c) sums[c] = (float8)(0.0f);
  const size_t group_bytes = (size_t)(k / 256) * 1152;
  // 0x3C00 is 1.0 in FP16: the product with ones sums the activations.
  const int8 ones = as_int8((uint8)(0x3C003C00u));
  #pragma nounroll
  for (uint b = 0; b < k / 256; ++b) {
    // The block headers, once for the block's eight sub-blocks.
    float d[CT], dmin[CT];
    uint3 packed[CT];
    #pragma unroll
    for (uint c = 0; c < CT; ++c) {
      global const uchar* block = weights + (((size_t)expert * n + first) / 8 + c) * group_bytes + b * 1152;
      d[c] = convert_float(as_half(intel_sub_group_block_read_us((global const ushort*)block)));
      dmin[c] = convert_float(as_half(intel_sub_group_block_read_us((global const ushort*)(block + 16))));
      packed[c] = (uint3)(intel_sub_group_block_read((global const uint*)(block + 32)),
                          intel_sub_group_block_read((global const uint*)(block + 64)),
                          intel_sub_group_block_read((global const uint*)(block + 96)));
    }
    #pragma unroll
    for (uint j = 0; j < 8; ++j) {
      const int8 mat_a_lo = as_int8(intel_sub_group_block_read8(tile_at)), mat_a_hi = as_int8(intel_sub_group_block_read8(tile_at + 64));
      tile_at += 128;
      float8 total = intel_sub_group_f16_f16_matrix_mad_k16(mat_a_lo, ones, (float8)(0.0f));
      total = intel_sub_group_f16_f16_matrix_mad_k16(mat_a_hi, ones, total);
      #pragma unroll
      for (uint c = 0; c < CT; ++c) {
        if (first + c * 8 >= n) continue;
        global const uchar* block = weights + (((size_t)expert * n + first) / 8 + c) * group_bytes + b * 1152;
        uint step, minimum;
        if (j < 4) {
          step = (packed[c].x >> (8 * j)) & 63u;
          minimum = (packed[c].y >> (8 * j)) & 63u;
        } else {
          const uint s = 8 * (j - 4), byte = (packed[c].z >> s) & 255u;
          step = (byte & 15u) | (((packed[c].x >> s) >> 6 & 3u) << 4);
          minimum = (byte >> 4) | (((packed[c].y >> s) >> 6 & 3u) << 4);
        }
        const uint8 raw = intel_sub_group_block_read8((global const uint*)(block + 128 + (j / 2) * 256)) >> (4 * (j & 1));
        uint w16[16];
        #pragma unroll
        for (uint w = 0; w < 8; ++w) {
          const uint word = ((const uint*)&raw)[w];
          PACK(word, w16, w);
        }
        float8 prod = intel_sub_group_f16_f16_matrix_mad_k16(mat_a_lo, as_int8(vload8(0, w16)), (float8)(0.0f));
        prod = intel_sub_group_f16_f16_matrix_mad_k16(mat_a_hi, as_int8(vload8(1, w16)), prod);
        sums[c] = fma(prod, (float8)(d[c] * (float)step), sums[c]);
        sums[c] = fma(total, (float8)(-dmin[c] * (float)minimum), sums[c]);
      }
    }
  }
  #pragma unroll
  for (uint c = 0; c < CT; ++c) {
    const uint col = first + c * 8 + lane;
    if (col < n) {
      float values[8];
      vstore8(sums[c], 0, values);
      for (uint i = 0; i < live; ++i) y[(size_t)ids[i] * n + col] = values[i];
    }
  }
}

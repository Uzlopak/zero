// A batch's Q4_K expert down projections on the matrix engine, grouped by expert, as moe_iq4xs_f16
// except that the FP16 activations have one row per routed slot (id = token * used + slot), read and
// written at that id. A value is q * (d * scale) - dmin * min per 32: the engine multiplies the 4-bit
// q exactly, and a second multiply by ones gives the activations' sum for the minimum.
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
                        global const uint* restrict order, global float* restrict y, uint k, uint n, uint capacity) {
  const uint expert = get_group_id(2), base = get_group_id(0) * 8, lane = get_sub_group_local_id();
  const uint first = get_group_id(1) * (64 * CT) + get_sub_group_id() * (8 * CT);
  const uint count = counts[expert];
  if (base >= count || first >= n) return;
  const uint live = min(count - base, 8u);
  uint ids[8];
  #pragma unroll
  for (uint i = 0; i < 8; ++i) ids[i] = order[(size_t)expert * capacity + base + min(i, live - 1)];
  // Lane i: address of token i's activations at step g (entries past the list repeat its last). Each
  // step broadcasts one lane per token as the uniform address of a block read.
  global const uint* at = words + (size_t)order[(size_t)expert * capacity + base + min(lane, live - 1)] * (k / 2);
  float8 sums[CT];
  #pragma unroll
  for (uint c = 0; c < CT; ++c) sums[c] = (float8)(0.0f);
  const size_t group_bytes = (size_t)(k / 256) * 1152;
  // 0x3C00 is 1.0 in FP16: the product with ones sums the activations.
  const int8 ones = as_int8((uint8)(0x3C003C00u));
  #pragma nounroll
  for (uint g = 0; g < k / 32; ++g) {
    uint a_lo[8], a_hi[8];
    #pragma unroll
    for (uint i = 0; i < 8; ++i) {
      // One block read per token: its 16 words of this k range, lane l gets words l and 8 + l.
      const uint2 v = intel_sub_group_block_read2((global const uint*)sub_group_broadcast((ulong)at, i));
      a_lo[i] = v.x;
      a_hi[i] = v.y;
    }
    at += 16;
    const int8 mat_a_lo = as_int8(vload8(0, a_lo)), mat_a_hi = as_int8(vload8(0, a_hi));
    float8 total = intel_sub_group_f16_f16_matrix_mad_k16(mat_a_lo, ones, (float8)(0.0f));
    total = intel_sub_group_f16_f16_matrix_mad_k16(mat_a_hi, ones, total);
    const uint j = g % 8;
    #pragma unroll
    for (uint c = 0; c < CT; ++c) {
      if (first + c * 8 >= n) continue;
      global const uchar* block = weights + (((size_t)expert * n + first) / 8 + c) * group_bytes + (g / 8) * 1152;
      const float d = convert_float(as_half(intel_sub_group_block_read_us((global const ushort*)block)));
      const float dmin = convert_float(as_half(intel_sub_group_block_read_us((global const ushort*)(block + 16))));
      const uint3 packed = (uint3)(intel_sub_group_block_read((global const uint*)(block + 32)),
                                   intel_sub_group_block_read((global const uint*)(block + 64)),
                                   intel_sub_group_block_read((global const uint*)(block + 96)));
      uint step, minimum;
      if (j < 4) {
        step = (packed.x >> (8 * j)) & 63u;
        minimum = (packed.y >> (8 * j)) & 63u;
      } else {
        const uint s = 8 * (j - 4), byte = (packed.z >> s) & 255u;
        step = (byte & 15u) | (((packed.x >> s) >> 6 & 3u) << 4);
        minimum = (byte >> 4) | (((packed.y >> s) >> 6 & 3u) << 4);
      }
      const uint8 raw = intel_sub_group_block_read8((global const uint*)(block + 128 + (j / 2) * 256)) >> (4 * (j & 1));
      uint b[16];
      #pragma unroll
      for (uint w = 0; w < 8; ++w) {
        const uint word = ((const uint*)&raw)[w];
        PACK(word, b, w);
      }
      float8 prod = intel_sub_group_f16_f16_matrix_mad_k16(mat_a_lo, as_int8(vload8(0, b)), (float8)(0.0f));
      prod = intel_sub_group_f16_f16_matrix_mad_k16(mat_a_hi, as_int8(vload8(1, b)), prod);
      sums[c] = fma(prod, (float8)(d * (float)step), sums[c]);
      sums[c] = fma(total, (float8)(-dmin * (float)minimum), sums[c]);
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

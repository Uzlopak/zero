// ze-options:
// The handwritten SIMD8 kernel covers four eight-row tiles. Its two X groups
// alternate 32-entry chunks so the grid need not reserve a group per chunk.
// Stateful addressing: words, weights, counts, order, starts and y are each under 4 GB (checked on the host), so
// every offset below is 32-bit.
// A batch's Q4_K expert down projections on the matrix engine, grouped by expert, as moe_iq4xs_f16:
// FP16 activations tiled per list (moe_tile_f16, of SiLU(gate) * up), y written at the entry's id.
// A value is q * (d * scale) - dmin * min per 32: the engine multiplies the 4-bit q exactly, and a second
// multiply by ones gives the activations' sum for the minimum.
// Weights are interleaved in groups of eight rows (qwen4_ze_interleave_q4k), so a row tile is one group
// and each field is a block read. Per 256 values: d[8] at 0, dmin[8] at 16, the packed scales and minima
// as three words of eight at 32, 64 and 96, then 32 words of nibbles per row from 128; sub-blocks 2p and
// 2p + 1 are the low and high nibbles of words 8p..8p+7.
// One subgroup of 8 takes up to TT tiles of eight entries of one expert's list and CT tiles of 8 rows
// (lane = row), 32 values of k at a time: it decodes the CT tiles' B operands once and runs every token
// tile against them, so each decoded weight feeds TT * 8 entries. Per entry the arithmetic and its order
// do not depend on the tiling. Grid: (tiles of 8 * TT entries, n / (64 * CT), experts); n is a multiple
// of 64 * CT.
#pragma OPENCL EXTENSION cl_intel_subgroup_matrix_multiply_accumulate : enable
#pragma OPENCL EXTENSION cl_intel_subgroups : enable
#pragma OPENCL EXTENSION cl_intel_subgroups_short : enable
#pragma OPENCL EXTENSION cl_khr_fp16 : enable
#define CT 2
#define TT 3
// FP16 of the low nibbles of word, four values, into dwords w * 2 and w * 2 + 1 of b.
#define PACK(word, b, w) { const uint low = (word) & 0x0F0F0F0Fu; vstore2(as_uint2(convert_half4(as_uchar4(low))), (w), b); }
__attribute__((intel_reqd_sub_group_size(8), reqd_work_group_size(64, 1, 1)))
kernel void moe_q4k_f16(global const uint* restrict words, global const uchar* restrict weights, global const uint* restrict counts,
                        global const uint* restrict order, global const uint* restrict starts, global float* restrict y, uint k,
                        uint n, uint capacity) {
  const uint expert = get_group_id(2), base = get_group_id(0) * 8 * TT, lane = get_sub_group_local_id();
  const uint first = get_group_id(1) * (64 * CT) + get_sub_group_id() * (8 * CT);
  // A length is in the lower half. The upper half is a pool slot's distance from the expert's number (expert_lists).
  const uint count = counts[expert] & 0xFFFFu, slot = expert + (uint)((int)counts[expert] >> 16);
  if (base >= count) return;
  // Token tiles holding an entry of the list; uniform across the subgroup.
  const uint tiles = min((count - base + 7) / 8, (uint)TT);
  const uint list_at = expert * capacity + base;
  // The group's tiles: tile t step g holds the A operands lo then hi, 128 dwords.
  const uint tile_at = (starts[expert] + base) * (k / 2);
  float8 sums[TT][CT];
  #pragma unroll
  for (uint t = 0; t < TT; ++t)
    #pragma unroll
    for (uint c = 0; c < CT; ++c) sums[t][c] = (float8)(0.0f);
  // Row tile c is group (expert * n + first) / 8 + c.
  const uint group_bytes = (k / 256) * 1152;
  const uint rows = (slot * n + first) / 8 * group_bytes;
  // 0x3C00 is 1.0 in FP16: the product with ones sums the activations.
  const int8 ones = as_int8((uint8)(0x3C003C00u));
  #pragma nounroll
  for (uint g = 0; g < k / 32; ++g) {
    const uint j = g % 8;
    int8 right_lo[CT], right_hi[CT];
    float scale[CT], offset[CT];
    #pragma unroll
    for (uint c = 0; c < CT; ++c) {
      global const uchar* block = weights + rows + c * group_bytes + (g / 8) * 1152;
      const float d = convert_float(as_half(intel_sub_group_block_read_us((global const ushort*)block)));
      const float dmin = convert_float(as_half(intel_sub_group_block_read_us((global const ushort*)(block + 16))));
      const uint px = intel_sub_group_block_read((global const uint*)(block + 32));
      const uint py = intel_sub_group_block_read((global const uint*)(block + 64));
      const uint pz = intel_sub_group_block_read((global const uint*)(block + 96));
      // Sub-blocks 0..3: 6 bits of bytes j of the first two words; 4..7: a nibble of byte j - 4 of the
      // third word and the top two bits of the first two words' byte j - 4.
      uint step, minimum;
      if (j < 4) {
        step = (px >> (8 * j)) & 63u;
        minimum = (py >> (8 * j)) & 63u;
      } else {
        const uint s = 8 * (j - 4), byte = (pz >> s) & 255u;
        step = (byte & 15u) | (((px >> s) >> 6 & 3u) << 4);
        minimum = (byte >> 4) | (((py >> s) >> 6 & 3u) << 4);
      }
      scale[c] = d * (float)step;
      offset[c] = -dmin * (float)minimum;
      // Lane l: words 8 (j / 2)..+7 of its row, the low or high nibbles.
      const uint8 raw = intel_sub_group_block_read8((global const uint*)(block + 128 + (j / 2) * 256)) >> (4 * (j & 1));
      uint w16[16];
      #pragma unroll
      for (uint w = 0; w < 8; ++w) {
        const uint word = ((const uint*)&raw)[w];
        PACK(word, w16, w);
      }
      right_lo[c] = as_int8(vload8(0, w16));
      right_hi[c] = as_int8(vload8(1, w16));
    }
    #pragma unroll
    for (uint t = 0; t < TT; ++t) {
      if (t >= tiles) break;
      global const uint* p = words + tile_at + t * 4 * k + g * 128;
      const int8 a_lo = as_int8(intel_sub_group_block_read8(p)), a_hi = as_int8(intel_sub_group_block_read8(p + 64));
      float8 total = intel_sub_group_f16_f16_matrix_mad_k16(a_lo, ones, (float8)(0.0f));
      total = intel_sub_group_f16_f16_matrix_mad_k16(a_hi, ones, total);
      #pragma unroll
      for (uint c = 0; c < CT; ++c) {
        float8 prod = intel_sub_group_f16_f16_matrix_mad_k16(a_lo, right_lo[c], (float8)(0.0f));
        prod = intel_sub_group_f16_f16_matrix_mad_k16(a_hi, right_hi[c], prod);
        sums[t][c] = fma(prod, (float8)(scale[c]), sums[t][c]);
        sums[t][c] = fma(total, (float8)(offset[c]), sums[t][c]);
      }
    }
  }
  #pragma unroll
  for (uint t = 0; t < TT; ++t) {
    if (t >= tiles) break;
    const uint live = min(count - base - t * 8, 8u);
    // The tile's list entries, one per lane (capacity is a multiple of 8, so all eight lie in the list's
    // space), broadcast in uniform control flow: the stores below run per lane's column.
    const uint ids = order[list_at + t * 8 + lane];
    uint id[8];
    #pragma unroll
    for (uint i = 0; i < 8; ++i) id[i] = sub_group_broadcast(ids, i);
    #pragma unroll
    for (uint c = 0; c < CT; ++c) {
      // Eight lanes write eight consecutive floats of row id[i]: first is a multiple of 16, so a 32-byte block.
      const uint out = first + c * 8;
      float values[8];
      vstore8(sums[t][c], 0, values);
      for (uint i = 0; i < live; ++i) intel_sub_group_block_write((global uint*)(y + (out + id[i] * n)), as_uint(values[i]));
    }
  }
}

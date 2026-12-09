// ze-options:
// Stateful addressing: words, weights, counts, order, starts and y are each under 4 GB (checked on the host), so
// every offset below is 32-bit.
// A batch's IQ4_XS expert products on the matrix engine, grouped by expert (moe_group), with FP16
// activations tiled per list (moe_tile_f16: list e from entry starts[e], one block read per A operand).
// The weights stay exact: the engine multiplies the int8 codebook entries, which FP16 holds exactly,
// and the scale per 32 is applied in FP32. y[id * n + row] for id = token * used + slot, the list entry.
// weights: experts matrices of n rows interleaved in groups of eight (qwen4_ze_interleave_iq4xs): per
// group and 256-value block, 1088 bytes of d[8] (f16), the 6-bit scales' high bits[8] (u16) and low bits
// [8] (u32), then nibble word w of row l at 64 + 32w + 4l. Sub-block j (32 values) is words 4j..4j+3,
// low nibbles first, then high nibbles; every field is one block read of the eight rows.
// One subgroup of 8 takes up to TT tiles of eight tokens of one expert's list and CT tiles of 8 rows
// (lane = row), 32 values of k at a time: it decodes the CT tiles' B operands once and runs every token
// tile against them, keeping one tile's A operands live, so each decoded weight feeds TT * 8 tokens.
// Grid: (token tiles of 8 * TT, n / (64 * CT), experts); n is a multiple of 64 * CT.
#pragma OPENCL EXTENSION cl_intel_subgroup_matrix_multiply_accumulate : enable
#pragma OPENCL EXTENSION cl_khr_fp16 : enable
#pragma OPENCL EXTENSION cl_intel_subgroups : enable
#pragma OPENCL EXTENSION cl_intel_subgroups_short : enable
#define CT 2
#define TT 4
// The 16 codebook values.
float codebook(uint i) {
  const uint word = i < 4 ? 0xBFAD9881u : i < 8 ? 0xF6EADDCFu : i < 12 ? 0x26190D01u : 0x71594535u;
  return (float)(as_int(word << (24u - 8u * (i & 3u))) >> 24);
}
__attribute__((intel_reqd_sub_group_size(8), reqd_work_group_size(64, 1, 1)))
kernel void moe_iq4xs_f16(global const uint* restrict words, global const uchar* restrict weights, global const uint* restrict counts,
                          global const uint* restrict order, global const uint* restrict starts, global float* restrict y, uint k, uint n,
                          uint capacity) {
  // pairs[i] = the FP16 codebook values of nibbles i & 15 and i >> 4, low half first: two neighbouring
  // nibbles of a row index one entry, which is a ready word of the matrix engine's B operand.
  local uint pairs[256];
  // Uniform across the work-group: a group past its expert's list leaves before the table and its barrier.
  if ((uint)get_group_id(0) * 8 * TT >= counts[get_group_id(2)]) return;
  for (uint e = get_local_id(0); e < 256; e += 64) pairs[e] = as_uint((half2)(convert_half(codebook(e & 15u)), convert_half(codebook(e >> 4))));
  barrier(CLK_LOCAL_MEM_FENCE);
  const uint expert = get_group_id(2), base = get_group_id(0) * 8 * TT, lane = get_sub_group_local_id();
  const uint first = get_group_id(1) * (64 * CT) + get_sub_group_id() * (8 * CT);
  const uint count = counts[expert];
  // Token tiles holding a token of the list; uniform across the subgroup.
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
  const uint group_bytes = (k / 256) * 1088;
  const uint rows = (expert * n + first) / 8 * group_bytes;
  #pragma nounroll
  for (uint g = 0; g < k / 32; ++g) {
    const uint j = g % 8;
    int8 right_lo[CT], right_hi[CT];
    float weight[CT];
    #pragma unroll
    for (uint c = 0; c < CT; ++c) {
      global const uchar* block = weights + rows + c * group_bytes + (g / 8) * 1088;
      const float d = convert_float(as_half(intel_sub_group_block_read_us((global const ushort*)block)));
      const uint high = intel_sub_group_block_read_us((global const ushort*)(block + 16));
      const uint low = intel_sub_group_block_read((global const uint*)(block + 32));
      const uint bits = ((low >> (4 * j)) & 15u) | (((high >> (2 * j)) & 3u) << 4);
      weight[c] = d * (float)((int)bits - 32);
      // Lane l: words 4j..4j+3 of its row.
      const uint4 raw = intel_sub_group_block_read4((global const uint*)(block + 64 + j * 128));
      uint b_lo[8], b_hi[8];
      #pragma unroll
      for (uint w = 0; w < 4; ++w) {
        // Bytes 4w..4w+3: their low nibbles are values 8w..8w+3 of b_lo, their high nibbles of b_hi.
        // l | l >> 4 puts the nibbles of bytes 0 and 1 in byte 0, those of bytes 2 and 3 in byte 2.
        const uint l = raw[w] & 0x0F0F0F0Fu, h = (raw[w] >> 4) & 0x0F0F0F0Fu, lp = l | (l >> 4), hp = h | (h >> 4);
        b_lo[2 * w] = pairs[lp & 255u];
        b_lo[2 * w + 1] = pairs[(lp >> 16) & 255u];
        b_hi[2 * w] = pairs[hp & 255u];
        b_hi[2 * w + 1] = pairs[(hp >> 16) & 255u];
      }
      right_lo[c] = as_int8(vload8(0, b_lo));
      right_hi[c] = as_int8(vload8(0, b_hi));
    }
    #pragma unroll
    for (uint t = 0; t < TT; ++t) {
      if (t >= tiles) break;
      global const uint* p = words + tile_at + t * 4 * k + g * 128;
      const int8 a_lo = as_int8(intel_sub_group_block_read8(p));
      const int8 a_hi = as_int8(intel_sub_group_block_read8(p + 64));
      #pragma unroll
      for (uint c = 0; c < CT; ++c) {
        float8 prod = intel_sub_group_f16_f16_matrix_mad_k16(a_lo, right_lo[c], (float8)(0.0f));
        prod = intel_sub_group_f16_f16_matrix_mad_k16(a_hi, right_hi[c], prod);
        sums[t][c] = fma(prod, (float8)(weight[c]), sums[t][c]);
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

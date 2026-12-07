// A batch's IQ4_XS expert products on the matrix engine, grouped by expert (moe_group), with FP16
// activations (f16_pack: each token's k values together). The weights stay exact: the engine
// multiplies the int8 codebook entries, which FP16 holds exactly, and the scale per 32 is applied
// in FP32. y[id * n + row] for id = token * used + slot.
// One subgroup of 8 takes up to TT tiles of eight tokens of one expert's list and 16 output rows (two
// column tiles, lane = row), 32 values of k at a time: each decoded weight tile feeds every token tile.
// Grid: (token tiles of 8 * TT, n / 128, experts). A block of 256 values is 136 bytes: f16 d, the
// 6-bit scales' high bits (u16) and low bits (u32), then 32 words of nibbles; sub-block j (32 values)
// is words 4j..4j+3, low nibbles first, then high nibbles.
#pragma OPENCL EXTENSION cl_intel_subgroup_matrix_multiply_accumulate : enable
#pragma OPENCL EXTENSION cl_khr_fp16 : enable
#pragma OPENCL EXTENSION cl_intel_subgroups : enable
#define CT 2
#define TT 2
// The 16 codebook values.
float codebook(uint i) {
  const uint word = i < 4 ? 0xBFAD9881u : i < 8 ? 0xF6EADDCFu : i < 12 ? 0x26190D01u : 0x71594535u;
  return (float)(as_int(word << (24u - 8u * (i & 3u))) >> 24);
}
__attribute__((intel_reqd_sub_group_size(8), reqd_work_group_size(64, 1, 1)))
kernel void moe_iq4xs_f16(global const uint* restrict words, global const uchar* restrict weights, global const uint* restrict counts,
                          global const uint* restrict order, global float* restrict y, uint k, uint n, uint used, uint capacity) {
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
  if (base >= count || first >= n) return;
  // Token tiles holding a token of the list; uniform across the subgroup.
  const uint tiles = min((count - base + 7) / 8, (uint)TT);
  global const uint* list = order + (size_t)expert * capacity + base;
  // Lane i: address of the activations of list entry 8t + i at step g (entries past the list repeat its
  // last). Each step broadcasts one lane per token as the uniform address of a block read.
  global const uint* at[TT];
  #pragma unroll
  for (uint t = 0; t < TT; ++t) at[t] = words + (size_t)(list[min(t * 8 + lane, count - base - 1)] / used) * (k / 2);
  float8 sums[TT][CT];
  #pragma unroll
  for (uint t = 0; t < TT; ++t)
    #pragma unroll
    for (uint c = 0; c < CT; ++c) sums[t][c] = (float8)(0.0f);
  const size_t row_bytes = (size_t)(k / 256) * 136;
  #pragma nounroll
  for (uint g = 0; g < k / 32; ++g) {
    int8 a_lo[TT], a_hi[TT];
    #pragma unroll
    for (uint t = 0; t < TT; ++t) {
      if (t >= tiles) break;
      uint lo[8], hi[8];
      #pragma unroll
      for (uint i = 0; i < 8; ++i) {
        // One block read per token: its 16 words of this k range, lane l gets words l and 8 + l.
        const uint2 v = intel_sub_group_block_read2((global const uint*)sub_group_broadcast((ulong)at[t], i));
        lo[i] = v.x;
        hi[i] = v.y;
      }
      a_lo[t] = as_int8(vload8(0, lo));
      a_hi[t] = as_int8(vload8(0, hi));
      at[t] += 16;
    }
    const uint j = g % 8;
    #pragma unroll
    for (uint c = 0; c < CT; ++c) {
      if (first + c * 8 >= n) continue;
      global const uchar* block = weights + ((size_t)expert * n + first + c * 8 + lane) * row_bytes + (g / 8) * 136;
      // d, the high scale bits and the low scale nibbles in one 8-byte load.
      const uint2 head = vload2(0, (global const uint*)block);
      const float d = convert_float(as_half2(head.x).x);
      const uint high = head.x >> 16, low = head.y;
      const uint bits = ((low >> (4 * j)) & 15u) | (((high >> (2 * j)) & 3u) << 4);
      const float weight = d * (float)((int)bits - 32);
      const uint4 raw = vload4(0, (global const uint*)(block + 8 + j * 16));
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
      const int8 right_lo = as_int8(vload8(0, b_lo)), right_hi = as_int8(vload8(0, b_hi));
      #pragma unroll
      for (uint t = 0; t < TT; ++t) {
        if (t >= tiles) break;
        float8 prod = intel_sub_group_f16_f16_matrix_mad_k16(a_lo[t], right_lo, (float8)(0.0f));
        prod = intel_sub_group_f16_f16_matrix_mad_k16(a_hi[t], right_hi, prod);
        sums[t][c] = fma(prod, (float8)(weight), sums[t][c]);
      }
    }
  }
  #pragma unroll
  for (uint t = 0; t < TT; ++t) {
    if (t >= tiles) break;
    const uint live = min(count - base - t * 8, 8u);
    #pragma unroll
    for (uint c = 0; c < CT; ++c) {
      const uint col = first + c * 8 + lane;
      if (col < n) {
        float values[8];
        vstore8(sums[t][c], 0, values);
        for (uint i = 0; i < live; ++i) y[(size_t)list[t * 8 + i] * n + col] = values[i];
      }
    }
  }
}

// A batch's IQ4_XS expert products on the matrix engine, grouped by expert (moe_group), with FP16
// activations (f16_pack: each token's k values together). The weights stay exact: the engine
// multiplies the int8 codebook entries, which FP16 holds exactly, and the scale per 32 is applied
// in FP32. y[id * n + row] for id = token * used + slot.
// One subgroup of 8 takes eight tokens of one expert's list and 16 output rows (two column tiles,
// lane = row), 32 values of k at a time. Grid: (token tiles of 8, n / 128, experts). A block of 256
// values is 136 bytes: f16 d, the 6-bit scales' high bits (u16) and low bits (u32), then 32 words of
// nibbles; sub-block j (32 values) is words 4j..4j+3, low nibbles first, then high nibbles.
#pragma OPENCL EXTENSION cl_intel_subgroup_matrix_multiply_accumulate : enable
#pragma OPENCL EXTENSION cl_khr_fp16 : enable
#define CT 2
// The 16 codebook values.
int4 codebook4(uint4 i) {
  const uint4 word = select(select((uint4)0xBFAD9881u, (uint4)0xF6EADDCFu, i > 3u),
                            select((uint4)0x26190D01u, (uint4)0x71594535u, i > 11u), i > 7u);
  return as_int4(word << (24u - 8u * (i & 3u))) >> 24;
}
#define PAIR(x, s, b, w) { const uint v = (x) >> (s); const uint4 bytes = (uint4)(v, v >> 8, v >> 16, v >> 24); vstore2(as_uint2(convert_half4(codebook4(bytes & 15u))), (w), b); }
__attribute__((intel_reqd_sub_group_size(8), reqd_work_group_size(64, 1, 1)))
kernel void moe_iq4xs_f16(global const uint* restrict words, global const uchar* restrict weights, global const uint* restrict counts,
                          global const uint* restrict order, global float* restrict y, uint k, uint n, uint used, uint capacity) {
  const uint expert = get_group_id(2), base = get_group_id(0) * 8, lane = get_sub_group_local_id();
  const uint first = get_group_id(1) * (64 * CT) + get_sub_group_id() * (8 * CT);
  const uint count = counts[expert];
  if (base >= count || first >= n) return;
  const uint live = min(count - base, 8u);
  uint ids[8];
  global const uint* a_ptrs[8];
  #pragma unroll
  for (uint i = 0; i < 8; ++i) {
    ids[i] = order[(size_t)expert * capacity + base + min(i, live - 1)];
    a_ptrs[i] = words + (size_t)(ids[i] / used) * (k / 2) + lane;
  }
  float8 sums[CT];
  #pragma unroll
  for (uint c = 0; c < CT; ++c) sums[c] = (float8)(0.0f);
  const size_t row_bytes = (size_t)(k / 256) * 136;
  #pragma nounroll
  for (uint g = 0; g < k / 32; ++g) {
    uint a_lo[8], a_hi[8];
    #pragma unroll
    for (uint i = 0; i < 8; ++i) {
      a_lo[i] = a_ptrs[i][0];
      a_hi[i] = a_ptrs[i][8];
      a_ptrs[i] += 16;
    }
    const int8 mat_a_lo = as_int8(vload8(0, a_lo)), mat_a_hi = as_int8(vload8(0, a_hi));
    const uint j = g % 8;
    #pragma unroll
    for (uint c = 0; c < CT; ++c) {
      if (first + c * 8 >= n) continue;
      global const uchar* block = weights + ((size_t)expert * n + first + c * 8 + lane) * row_bytes + (g / 8) * 136;
      const float d = vload_half(0, (global const half*)block);
      const uint high = *(global const ushort*)(block + 2), low = *(global const uint*)(block + 4);
      const uint bits = ((low >> (4 * j)) & 15u) | (((high >> (2 * j)) & 3u) << 4);
      const float weight = d * (float)((int)bits - 32);
      const uint4 raw = vload4(0, (global const uint*)(block + 8 + j * 16));
      uint b_lo[8], b_hi[8];
      #pragma unroll
      for (uint w = 0; w < 4; ++w) {
        PAIR(raw[w], 0, b_lo, w);
        PAIR(raw[w], 4, b_hi, w);
      }
      float8 prod = intel_sub_group_f16_f16_matrix_mad_k16(mat_a_lo, as_int8(vload8(0, b_lo)), (float8)(0.0f));
      prod = intel_sub_group_f16_f16_matrix_mad_k16(mat_a_hi, as_int8(vload8(0, b_hi)), prod);
      sums[c] = fma(prod, (float8)(weight), sums[c]);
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

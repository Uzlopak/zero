// A batch's IQ4_XS expert products on the matrix engine, grouped by expert (moe_group). Activations
// are int8 with a scale per 32 (q8_pack without tiling: scales [block][token], then each token's k
// bytes together). IQ4_XS values are int8 codebook entries with a scale per 32, so the weights are
// exact. y[id * n + row] for id = token * used + slot.
// One subgroup of 8 takes eight tokens of one expert's list and 16 output rows (two column tiles,
// lane = row). Grid: (token tiles of 8, n / 128, experts). A block of 256 values is 136 bytes: f16 d,
// the 6-bit scales' high bits (u16) and low bits (u32), then 32 words of nibbles; sub-block j (32
// values) is words 4j..4j+3, low nibbles first, then high nibbles.
#pragma OPENCL EXTENSION cl_intel_subgroup_matrix_multiply_accumulate : enable
#define CT 2
// The 16 codebook values as int8, four to a word.
uint4 codebook(uint4 i) {
  const uint4 word = select(select((uint4)0xBFAD9881u, (uint4)0xF6EADDCFu, i > 3u),
                            select((uint4)0x26190D01u, (uint4)0x71594535u, i > 11u), i > 7u);
  return (word >> (8u * (i & 3u))) & 255u;
}
uint pack4(uint4 nibbles) {
  const uint4 v = codebook(nibbles);
  return v.x | (v.y << 8) | (v.z << 16) | (v.w << 24);
}
__attribute__((intel_reqd_sub_group_size(8), reqd_work_group_size(64, 1, 1)))
kernel void moe_iq4xs_xmx(global const uint* words, global const uchar* weights, global const uint* counts,
                          global const uint* order, global float* y, uint m, uint k, uint n, uint used,
                          uint capacity) {
  const uint expert = get_group_id(2), base = get_group_id(0) * 8, lane = get_sub_group_local_id();
  const uint first = get_group_id(1) * (64 * CT) + get_sub_group_id() * (8 * CT);
  const uint count = counts[expert];
  if (base >= count || first >= n) return;
  const uint live = min(count - base, 8u), blocks = k / 32;
  uint ids[8];
  #pragma unroll
  for (uint i = 0; i < 8; ++i) ids[i] = order[expert * capacity + base + min(i, live - 1)];
  float sums[CT * 8];
  #pragma unroll
  for (uint i = 0; i < CT * 8; ++i) sums[i] = 0.0f;
  const size_t row_bytes = (size_t)(k / 256) * 136;
  #pragma nounroll
  for (uint g = 0; g < blocks; ++g) {
    // Component r of this lane is word `lane` of the block of token r.
    uint a_words[8];
    float scale[8];
    #pragma unroll
    for (uint i = 0; i < 8; ++i) {
      const uint token = ids[i] / used;
      a_words[i] = words[m * blocks + token * (k / 4) + g * 8 + lane];
      scale[i] = as_float(words[g * m + token]);
    }
    const int8 a = as_int8(vload8(0, a_words));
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
      uint b_words[8];
      #pragma unroll
      for (uint w = 0; w < 4; ++w) {
        const uint4 bytes = (uint4)(raw[w], raw[w] >> 8, raw[w] >> 16, raw[w] >> 24);
        b_words[w] = pack4(bytes & 15u);
        b_words[4 + w] = pack4((bytes >> 4) & 15u);
      }
      const int8 product = intel_sub_group_i8_i8_matrix_mad_k32(a, as_int8(vload8(0, b_words)), (int8)(0));
      int p[8];
      vstore8(product, 0, p);
      #pragma unroll
      for (uint i = 0; i < 8; ++i) sums[c * 8 + i] = fma((float)p[i], scale[i] * weight, sums[c * 8 + i]);
    }
  }
  #pragma unroll
  for (uint c = 0; c < CT; ++c)
    #pragma unroll
    for (uint i = 0; i < 8; ++i)
      if (i < live && first + c * 8 < n) y[(size_t)ids[i] * n + first + c * 8 + lane] = sums[c * 8 + i];
}

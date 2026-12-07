// A batch's Q4_K expert down projections on the matrix engine, grouped by expert. As moe_iq4xs_xmx,
// except that the int8 activations have one row per routed slot (id = token * used + slot), read and
// written at that id. A value is q * (d * scale) - dmin * min per 32: the matrix engine multiplies
// the 4-bit q exactly, and a second multiply by ones gives the activations' sum for the minimum.
// A block of 256 values is 144 bytes: f16 d and dmin, 12 bytes of 6-bit scales and mins, then 32
// words of nibbles; sub-blocks 2p and 2p+1 are the low and high nibbles of words 8p..8p+7.
#pragma OPENCL EXTENSION cl_intel_subgroup_matrix_multiply_accumulate : enable
#define CT 2
__attribute__((intel_reqd_sub_group_size(8), reqd_work_group_size(64, 1, 1)))
kernel void moe_q4k_xmx(global const uint* words, global const uchar* weights, global const uint* counts,
                        global const uint* order, global float* y, uint m, uint k, uint n, uint capacity) {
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
  const size_t row_bytes = (size_t)(k / 256) * 144;
  #pragma nounroll
  for (uint g = 0; g < blocks; ++g) {
    uint a_words[8];
    float scale[8];
    #pragma unroll
    for (uint i = 0; i < 8; ++i) {
      a_words[i] = words[m * blocks + ids[i] * (k / 4) + g * 8 + lane];
      scale[i] = as_float(words[g * m + ids[i]]);
    }
    const int8 a = as_int8(vload8(0, a_words));
    int total[8];
    vstore8(intel_sub_group_i8_i8_matrix_mad_k32(a, as_int8((uint8)(0x01010101u)), (int8)(0)), 0, total);
    const uint j = g % 8;
    #pragma unroll
    for (uint c = 0; c < CT; ++c) {
      if (first + c * 8 >= n) continue;
      global const uchar* block = weights + ((size_t)expert * n + first + c * 8 + lane) * row_bytes + (g / 8) * 144;
      const float d = vload_half(0, (global const half*)block), dmin = vload_half(0, (global const half*)(block + 2));
      const uint3 packed = vload3(0, (global const uint*)(block + 4));
      // Scale j < 4 is byte j; later ones take two more bits from earlier bytes.
      uint step, minimum;
      if (j < 4) {
        step = (packed.x >> (8 * j)) & 63u;
        minimum = (packed.y >> (8 * j)) & 63u;
      } else {
        const uint s = 8 * (j - 4), byte = (packed.z >> s) & 255u;
        step = (byte & 15u) | (((packed.x >> s) >> 6 & 3u) << 4);
        minimum = (byte >> 4) | (((packed.y >> s) >> 6 & 3u) << 4);
      }
      const uint8 raw = vload8(0, (global const uint*)(block + 16 + (j / 2) * 32));
      const uint8 q = (raw >> (4 * (j & 1))) & 0x0F0F0F0Fu;
      const int8 product = intel_sub_group_i8_i8_matrix_mad_k32(a, as_int8(q), (int8)(0));
      int p[8];
      vstore8(product, 0, p);
      const float up = d * (float)step, down = dmin * (float)minimum;
      #pragma unroll
      for (uint i = 0; i < 8; ++i)
        sums[c * 8 + i] = fma((float)p[i] * up - (float)total[i] * down, scale[i], sums[c * 8 + i]);
    }
  }
  #pragma unroll
  for (uint c = 0; c < CT; ++c)
    #pragma unroll
    for (uint i = 0; i < 8; ++i)
      if (i < live && first + c * 8 < n) y[(size_t)ids[i] * n + first + c * 8 + lane] = sums[c * 8 + i];
}

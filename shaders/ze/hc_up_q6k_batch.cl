// hc_up_q6k over a batch: y[token * ystride + row] = dot(Q6_K row, x + token * xstride), k = 256 (one
// block per row), in FP32. Native SIMD8, lane = row: each lane decodes its row once and multiplies it
// with eight tokens; a token's activations are block-read eight at a time and value j is broadcast from
// lane j, so no lanes are reduced. 16 subgroups of 8 rows per workgroup; grid (n / 128, m / 8).
// Q6_K block (212 bytes): ql[128] low nibbles, qh[64] high bit pairs, int8 scales[16], f16 d. Value
// 128h + 32q + l (h < 2, q < 4, l < 32) is the nibble of ql[64h + 32(q & 1) + l] (low for q < 2), or'd
// with bits 2q..2q+1 of qh[32h + l] shifted to bits 4..5, minus 32, times d * scales[8h + 2q + l / 16].
#pragma OPENCL EXTENSION cl_intel_subgroups : enable
#define T 8
__attribute__((intel_reqd_sub_group_size(8), reqd_work_group_size(128, 1, 1)))
kernel void hc_up_q6k_batch(global const float* restrict x, global const uchar* restrict weights, global float* restrict y,
                            uint m, uint n, uint xstride, uint ystride) {
  const uint lane = get_sub_group_local_id(), first = (get_group_id(0) * 16 + get_sub_group_id()) * 8;
  const uint token = get_group_id(1) * T;
  if (first >= n || token >= m) return;
  const uint live = min(m - token, (uint)T);
  global const uchar* block = weights + (size_t)min(first + lane, n - 1) * 212;
  const float d = vload_half(0, (global const half*)(block + 208));
  float acc[T];
  #pragma unroll
  for (uint t = 0; t < T; ++t) acc[t] = 0.0f;
  #pragma nounroll
  for (uint h = 0; h < 2; ++h) {
    const uint2 scales = vload2(0, (global const uint*)(block + 192 + 8 * h));  // scales 8h..8h+7
    #pragma nounroll
    for (uint o = 0; o < 4; ++o) {
      // Values l = 8o..8o+7 of each quarter: ql bytes for quarters 0 and 2, for 1 and 3, and qh bytes.
      const uint2 even = vload2(0, (global const uint*)(block + 64 * h + 8 * o));
      const uint2 odd = vload2(0, (global const uint*)(block + 64 * h + 32 + 8 * o));
      const uint2 tops = vload2(0, (global const uint*)(block + 128 + 32 * h + 8 * o));
      #pragma unroll
      for (uint q = 0; q < 4; ++q) {
        const uint2 nibbles = (q & 1) ? odd : even;
        const uint2 bits = ((q < 2 ? nibbles : nibbles >> 4) & 0x0F0F0F0Fu) | (((tops >> (2 * q)) & 0x03030303u) << 4);
        // Each byte q (below 64) to the int8 q - 32, without carries between bytes.
        const float8 w = convert_float8(as_char8((bits + 0x60606060u) ^ 0x80808080u));
        // Scale 8h + 2q + o / 2: byte 2(q & 1) + o / 2 of word q / 2.
        const float scale = d * (float)as_char((uchar)((q < 2 ? scales.x : scales.y) >> (16 * (q & 1) + 8 * (o / 2))));
        const uint at = 128 * h + 32 * q + 8 * o;
        #pragma unroll
        for (uint t = 0; t < T; ++t) {
          const float a = as_float(intel_sub_group_block_read((global const uint*)(x + (size_t)(token + min(t, live - 1)) * xstride + at)));
          float part = 0.0f;
          #pragma unroll
          for (uint j = 0; j < 8; ++j) part = fma(w[j], sub_group_broadcast(a, j), part);
          acc[t] = fma(part, scale, acc[t]);
        }
      }
    }
  }
  if (first + lane < n)
    #pragma unroll
    for (uint t = 0; t < T; ++t)
      if (t < live) y[(size_t)(token + t) * ystride + first + lane] = acc[t];
}

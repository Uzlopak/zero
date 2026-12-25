// ze-options:
// hc_up_mix for short prompt pieces: 16 tokens and 32 channels a group. hc_up_mix_batch16 takes 32 tokens and 64
// channels, so it does up to twice the work a piece needs; below 49 tokens this kernel is faster, with the same bits
// (studio/hc_up_mix_batch16/README.md).
// Stateful addressing: x, weights, residual, w, norms and mixed are each under 4 GB.
// hc_up_q6k_batch with hc_mix folded in, as hc_up_q6k does for one token: the gates never leave SLM.
// x holds the rank rows in tiles of eight tokens: value i of token t is float (t / 8) * 8 * xstride + i * 8 + t % 8.
// gate[t][s][c] = dot(Q6_K row s * width + c, token t), k = 256, in FP32 and in hc_up_q6k_batch's
// order; then mixed[t][c] = mean over s of normed[t][s][c] * sigmoid(gate[t][s][c]) in hc_mix's order,
// with normed = (residual * r) * w rebuilt from the norms hc_pack stores (r per token and stream).
// A work-group of 16 subgroups of 8 takes channels c0 .. c0 + 31 of all four streams for 16 tokens:
// subgroup g takes stream g / 4, channels c0 + 8 (g % 4) + lane (lane = row). Each lane decodes its row
// once and multiplies it with the sixteen tokens; eight values of eight tokens are block-read together and
// value j of token t is broadcast from lane t % 8. Grid (ceil(m / 16), width / 32): the token tiles of one channel group run back to back, so its weight rows stay cached.
// Q6_K block (212 bytes): ql[128] low nibbles, qh[64] high bit pairs, int8 scales[16], f16 d. Value
// 128h + 32q + l (h < 2, q < 4, l < 32) is the nibble of ql[64h + 32(q & 1) + l] (low for q < 2), or'd
// with bits 2q..2q+1 of qh[32h + l] shifted to bits 4..5, minus 32, times d * scales[8h + 2q + l / 16].
#pragma OPENCL EXTENSION cl_intel_subgroups : enable
#define T 16
#define C 32
#define SG 8
#define STREAMS 4
__attribute__((intel_reqd_sub_group_size(8), reqd_work_group_size(128, 1, 1)))
kernel void hc_up_mix_short(global const float* restrict x, global const uchar* restrict weights,
                            global const float* restrict residual, global const float* restrict w,
                            global const float* restrict norms, global float* restrict mixed, uint m, uint width,
                            uint xstride) {
  local float gates[T][STREAMS][C];
  const uint lane = get_sub_group_local_id(), sg = get_sub_group_id(), stream = sg / (C / SG);
  const uint c0 = get_group_id(1) * C, channel = (sg % (C / SG)) * SG + lane, row = stream * width + c0 + channel;
  const uint token = get_group_id(0) * T, live = min(m - token, (uint)T);
  if (token >= m) return;
  global const uchar* block = weights + (size_t)row * 212;
  const float d = vload_half(0, (global const half*)(block + 208));
  // The tiles of tokens 0..7 and 8..15; past the last live tile it is repeated.
  global const uint* xt[T/8];
  #pragma unroll
  for (uint i = 0; i < T/8; ++i) xt[i] = (global const uint*)x + (size_t)(token + min(i * 8, (live - 1) & ~7u)) * xstride;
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
        const float8 wq = convert_float8(as_char8((bits + 0x60606060u) ^ 0x80808080u));
        // Scale 8h + 2q + o / 2: byte 2(q & 1) + o / 2 of word q / 2.
        const float scale = d * (float)as_char((uchar)((q < 2 ? scales.x : scales.y) >> (16 * (q & 1) + 8 * (o / 2))));
        const uint at = 128 * h + 32 * q + 8 * o;
        float8 a[T/8];
        #pragma unroll
        for (uint i = 0; i < T/8; ++i) a[i] = as_float8(intel_sub_group_block_read8(xt[i] + at * 8));
        #pragma unroll
        for (uint t = 0; t < T; ++t) {
          float part = 0.0f;
          #pragma unroll
          for (uint j = 0; j < 8; ++j) part = fma(wq[j], sub_group_broadcast(a[t/8][j], t%8), part);
          acc[t] = fma(part, scale, acc[t]);
        }
      }
    }
  }
  // Logical subgroup 8 is native SIMD8: lane l writes channel 8g+l;
  // adjacent channel words have stride one across SLM banks.
  #pragma unroll
  for (uint t = 0; t < T; ++t) gates[t][stream][channel] = acc[t];
  barrier(CLK_LOCAL_MEM_FENCE);
  // Work-item i mixes channel c0 + i % 32 of tokens i / 32 + 4h for h < 4. A subgroup's eight lanes take eight
  // consecutive channels from `first` (32-byte aligned: width is a multiple of 32) and one token (id / 32 is the
  // same for all of them), so the loads and the store are block accesses.
  const uint id = get_local_id(0), c = id % C, first = c0 + (c & ~(SG - 1u));
  // w does not depend on the token: its four streams are read once.
  float ws[STREAMS];
  #pragma unroll
  for (uint s = 0; s < STREAMS; ++s) ws[s] = as_float(intel_sub_group_block_read((global const uint*)(w + s * width + first)));
  #pragma unroll
  for (uint half_ = 0; half_ < T / STREAMS; ++half_) {
    const uint t = id / C + STREAMS * half_;
    if (t >= live) break;
    const uint at = (token + t) * STREAMS;
    float sum = 0.0f;
    #pragma unroll
    for (uint s = 0; s < STREAMS; ++s) {
      const float r = as_float(intel_sub_group_block_read((global const uint*)(residual + (at + s) * width + first)));
      const float normed = r * norms[at + s] * ws[s];
      sum += normed / (1.0f + exp(-gates[t][s][c]));
    }
    intel_sub_group_block_write((global uint*)(mixed + (token + t) * width + first), as_uint(sum / (float)STREAMS));
  }
}

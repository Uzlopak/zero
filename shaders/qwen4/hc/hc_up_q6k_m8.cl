// hc_up_q6k_m8: hc_up_q6k_m for up to 8 tokens (the same expressions in the same order, so each token's result is bit-identical); the verify trunk uses it above 4 tokens.
// ze-options:
// Stateful addressing: weights, x, residual, w, norms and mixed are all under 4 GB.
// hc_up_q6k over m <= 8 tokens (the verify trunk): each row's block is decoded once per pair and used for each
// token's gate with hc_up_q6k's own expressions in its order, so each token's results are bit-identical to
// hc_up_q6k run on it alone. x: m rows of xstride (the first 256 used); residual: m rows of [STREAMS][width];
// norms: m rows of STREAMS; mixed: m rows of width. As hc_up_q6k: the up matrix is Q6_K, one block wide,
// STREAMS * width rows, row s * width + c giving gate[s][c] = dot(row, x); mixed[c] = mean over s of
// residual[s][c] * norms[s] * w[s][c] * sigmoid(gate[s][c]). Blocks padded to 212 bytes: 128 bytes of low
// nibbles, 64 of high bit pairs, 16 int8 scales, d (half) at 208; in half h, byte l of the 32 at
// 64h + 32 * part holds values l + 32 * part (low nibble) and l + 32 * (part + 2) (high nibble), with high
// bits 2p of byte l of the 32 at 128 + 32h; scale h * 8 + 2p + l / 16 covers 16 of them.
// SIMD8: a group of 16 subgroups of 8 takes the 4R values c0 .. c0 + 4R - 1 of every stream; subgroup g takes
// stream g / 4, rows c0 + (g % 4) R + r. Lane l block-reads nibble words l + 8i and high-bit words l, l + 8.
// Tokens are taken in pairs, the rows once per pair: a pair's x (256 values each) is loaded before the rows;
// a pair's missing second token reads the last token again and drops its sums.
// The gates meet in SLM. Grid: width / (4R).
#pragma OPENCL EXTENSION cl_intel_subgroups : enable
#define R 2
#define STREAMS 4
#define TOKENS 8
__attribute__((intel_reqd_sub_group_size(8), reqd_work_group_size(128, 1, 1)))
kernel void hc_up_q6k_m8(global const float* restrict x, global const uchar* restrict weights,
                        global const float* restrict residual, global const float* restrict w,
                        global const float* restrict norms, global float* restrict mixed, uint width, uint xstride,
                        uint m) {
  // One SIMD8 lane per column in the mix, with consecutive lanes reading consecutive SLM words.
  local float gates[TOKENS][STREAMS][4 * R];
  const uint group = get_sub_group_id(), lane = get_sub_group_local_id(), stream = group / 4;
  const uint c0 = get_group_id(0) * 4 * R, local_first = (group % 4) * R;
  const uint first = stream * width + c0 + local_first;
  // Lanes 0-3 take the first 16 values of each 32, lanes 4-7 the second: scale index + 1, so the odd byte of
  // each scale pair (2p, 2p + 1): one shift picks it with no indexing into the scale bytes.
  const uint shift = 8 * (lane / 4);
  #pragma nounroll
  for (uint pair = 0; pair < m; pair += 2) {
    // Lane l's x: values h * 128 + p * 32 + 4l .. + 3 of each token, index h * 4 + p.
    float4 xs[2][8];
    #pragma unroll
    for (uint i = 0; i < 8; ++i) {
      xs[0][i] = vload4(0, x + pair * xstride + (i >> 2) * 128 + (i & 3) * 32 + 4 * lane);
      xs[1][i] = vload4(0, x + min(pair + 1, m - 1) * xstride + (i >> 2) * 128 + (i & 3) * 32 + 4 * lane);
    }
    // Row r's block as a 32-bit byte offset (so its loads use the stateful addressing), one 212-byte block per row.
    uint offset = first * 212;
    #pragma unroll 2
    for (uint r = 0; r < R; ++r, offset += 212) {
      global const uchar* block = weights + offset;
      const float d = vload_half(0, (global const half*)(block + 208));
      const uint4 words = intel_sub_group_block_read4((global const uint*)block);
      const uint2 tops = intel_sub_group_block_read2((global const uint*)(block + 128));
      // One load for the 16 scales: the same address on every lane. Word 2h holds the scales of parts 0 and 1
      // of half h, word 2h + 1 those of parts 2 and 3.
      const uint4 sc = vload4(0, (global const uint*)(block + 192));
      float sum[2];
      #pragma unroll
      for (uint t = 0; t < 2; ++t) sum[t] = 0.0f;
      #pragma unroll
      for (uint h = 0; h < 2; ++h) {
        const uint low0 = h ? words.z : words.x, low1 = h ? words.w : words.y, top = h ? tops.y : tops.x;
        // Part p = (x, y, z, w): low nibbles of word part & 1 (p < 2) or high nibbles (p >= 2), high bits 2p of top.
        // (q + 96) ^ 128 per byte is q - 32 as a signed byte (q < 64, so no carries).
        const uint4 q = (((uint4)((low0 & 0x0F0F0F0Fu) | ((top << 4) & 0x30303030u),
                                  (low1 & 0x0F0F0F0Fu) | ((top << 2) & 0x30303030u),
                                  ((low0 >> 4) & 0x0F0F0F0Fu) | (top & 0x30303030u),
                                  ((low1 >> 4) & 0x0F0F0F0Fu) | ((top >> 2) & 0x30303030u))) + 0x60606060u) ^ 0x80808080u;
        const uint s0 = h ? sc.z : sc.x, s1 = h ? sc.w : sc.y;
        const float4 scale = d * convert_float4((int4)(as_char((uchar)(s0 >> shift)), as_char((uchar)(s0 >> (shift + 16))),
                                                       as_char((uchar)(s1 >> shift)), as_char((uchar)(s1 >> (shift + 16)))));
        const float4 v0 = convert_float4(as_char4(q.x)), v1 = convert_float4(as_char4(q.y));
        const float4 v2 = convert_float4(as_char4(q.z)), v3 = convert_float4(as_char4(q.w));
        // Parts in the order 0, 2, 1, 3 for each token, as hc_up_q6k adds them.
        #pragma unroll
        for (uint t = 0; t < 2; ++t) {
          sum[t] = fma(dot(v0, xs[t][h * 4]), scale.x, sum[t]);
          sum[t] = fma(dot(v2, xs[t][h * 4 + 2]), scale.z, sum[t]);
          sum[t] = fma(dot(v1, xs[t][h * 4 + 1]), scale.y, sum[t]);
          sum[t] = fma(dot(v3, xs[t][h * 4 + 3]), scale.w, sum[t]);
        }
      }
      #pragma unroll
      for (uint t = 0; t < 2; ++t) {
        if (pair + t >= m) break;
        const float total = sub_group_reduce_add(sum[t]);
        if (lane == 0) gates[pair + t][stream][local_first + r] = total;
      }
    }
  }
  barrier(CLK_LOCAL_MEM_FENCE);
  // Item t * 4R + j mixes value c0 + j of token t; each SIMD8 subgroup mixes one token.
  const uint id = get_local_id(0), t = id / (4 * R), j = id % (4 * R);
  if (t < m) {
    const uint c = c0 + j;
    global const float* res = residual + t * STREAMS * width;
    float sum = 0.0f;
    #pragma unroll
    for (uint s = 0; s < STREAMS; ++s)
      sum += res[s * width + c] * norms[t * STREAMS + s] * w[s * width + c] / (1.0f + exp(-gates[t][s][j]));
    mixed[t * width + c] = sum / (float)STREAMS;
  }
}

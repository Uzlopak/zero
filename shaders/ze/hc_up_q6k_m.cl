// hc_up_q6k over m <= 4 tokens (the verify trunk): each row's block is decoded once and multiplied into every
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
#define R 8
#define STREAMS 4
#define TOKENS 4
__attribute__((intel_reqd_sub_group_size(8), reqd_work_group_size(128, 1, 1)))
kernel void hc_up_q6k_m(global const float* restrict x, global const uchar* restrict weights,
                        global const float* restrict residual, global const float* restrict w,
                        global const float* restrict norms, global float* restrict mixed, uint width, uint xstride,
                        uint m) {
  local float gates[TOKENS][STREAMS][4 * R];
  const uint group = get_sub_group_id(), lane = get_sub_group_local_id(), stream = group / 4;
  const uint c0 = get_group_id(0) * 4 * R, local_first = (group % 4) * R;
  const uint first = stream * width + c0 + local_first;
  const uint is = lane / 4;
  #pragma nounroll
  for (uint pair = 0; pair < m; pair += 2) {
    // Lane l's x: values h * 128 + p * 32 + 4l .. + 3 of each token, index h * 4 + p.
    float4 xs[2][8];
    #pragma unroll
    for (uint i = 0; i < 8; ++i) {
      xs[0][i] = vload4(0, x + (size_t)pair * xstride + (i >> 2) * 128 + (i & 3) * 32 + 4 * lane);
      xs[1][i] = vload4(0, x + (size_t)min(pair + 1, m - 1) * xstride + (i >> 2) * 128 + (i & 3) * 32 + 4 * lane);
    }
    #pragma unroll 2
    for (uint r = 0; r < R; ++r) {
      global const uchar* block = weights + (size_t)(first + r) * 212;
      const float d = vload_half(0, (global const half*)(block + 208));
      const uint4 words = intel_sub_group_block_read4((global const uint*)block);
      const uint2 tops = intel_sub_group_block_read2((global const uint*)(block + 128));
      const uchar16 scales = as_uchar16(vload4(0, (global const uint*)(block + 192)));
      float sum[2];
      #pragma unroll
      for (uint t = 0; t < 2; ++t) sum[t] = 0.0f;
      #pragma unroll
      for (uint i = 0; i < 4; ++i) {
        const uint h = i >> 1, part = i & 1, bits = words[i], top = h ? tops.y : tops.x;
        const uint4 low = (uint4)(bits, bits >> 8, bits >> 16, bits >> 24);
        const uint4 pairs = (uint4)(top, top >> 8, top >> 16, top >> 24);
        #pragma unroll
        for (uint upper = 0; upper < 2; ++upper) {
          const uint p = part + 2 * upper;
          const uint4 q = ((upper ? low >> 4 : low) & 15u) | (((pairs >> (2 * p)) & 3u) << 4);
          const float scale = d * (float)as_char(((const uchar*)&scales)[h * 8 + p * 2 + is]);
          const float4 values = convert_float4(convert_int4(q) - 32);
          #pragma unroll
          for (uint t = 0; t < 2; ++t) sum[t] = fma(dot(values, xs[t][h * 4 + p]), scale, sum[t]);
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
  // Item t * 4R + j mixes value c0 + j of token t.
  const uint id = get_local_id(0), t = id / (4 * R), j = id % (4 * R);
  if (t < m) {
    const uint c = c0 + j;
    global const float* res = residual + (size_t)t * STREAMS * width;
    float sum = 0.0f;
    #pragma unroll
    for (uint s = 0; s < STREAMS; ++s)
      sum += res[s * width + c] * norms[t * STREAMS + s] * w[s * width + c] / (1.0f + exp(-gates[t][s][j]));
    mixed[(size_t)t * width + c] = sum / (float)STREAMS;
  }
}

// The hyper-connection up projection with the stream mix folded in, for one token. The up matrix is Q6_K,
// one block (256 values) wide, STREAMS * width rows, row s * width + c giving gate[s][c] = dot(row, x).
// mixed[c] = mean over s of normed[s][c] * sigmoid(gate[s][c]), normed[s][c] = residual[s][c] * norms[s] *
// w[s][c] as hc_norm computes it (hc_down_decode stores norms). Blocks are padded to 212 bytes: 128 bytes of low
// nibbles, 64 of high bit pairs, 16 int8 scales, d (half) at 208. In each 128-value half h, byte l of the 32
// at 64h + 32 * part holds values l + 32 * part (low nibble) and l + 32 * (part + 2) (high nibble), with high
// bits 2p of byte l of the 32 at 128 + 32h for value l + 32p; scale h * 8 + 2p + l / 16 covers 16 of them.
// SIMD8, the native width: a group of 16 subgroups of 8 takes the 4R values c0 .. c0 + 4R - 1 of every
// stream; subgroup g takes stream g / 4, values c0 + (g % 4) R + r for r < R, one row each. Lane l block-
// reads nibble words l + 8i (i = 0..3: half i >> 1, part i & 1, bytes 4l..4l+3) and high-bit words l and
// l + 8 (halves 0 and 1), each read one contiguous 32-byte row across the eight lanes, and loads its 32
// values of x once. The gates meet in SLM. Grid: width / (4R).
#pragma OPENCL EXTENSION cl_intel_subgroups : enable
#define R 8
#define STREAMS 4
__attribute__((intel_reqd_sub_group_size(8), reqd_work_group_size(128, 1, 1)))
kernel void hc_up_q6k(global const float* restrict x, global const uchar* restrict weights,
                      global const float* restrict residual, global const float* restrict w,
                      global const float* restrict norms, global float* restrict mixed, uint width) {
  local float gates[STREAMS][4 * R];
  const uint group = get_sub_group_id(), lane = get_sub_group_local_id(), stream = group / 4;
  const uint c0 = get_group_id(0) * 4 * R, local_first = (group % 4) * R;
  const uint first = stream * width + c0 + local_first;
  // a[h][p]: x[h * 128 + p * 32 + 4 * lane .. + 3].
  float4 a[2][4];
  #pragma unroll
  for (uint h = 0; h < 2; ++h)
    #pragma unroll
    for (uint p = 0; p < 4; ++p) a[h][p] = vload4(0, x + h * 128 + p * 32 + 4 * lane);
  // Lanes 0-3 take the first 16 values of each 32, lanes 4-7 the second: scale index + 1, so the odd byte of
  // each scale pair (2p, 2p + 1): one shift picks it with no indexing into the scale bytes.
  const uint shift = 8 * (lane / 4);
  // Row r's block; it steps by one 212-byte block per row.
  global const uchar* block = weights + (size_t)first * 212;
  #pragma unroll 2
  for (uint r = 0; r < R; ++r, block += 212) {
    const float d = vload_half(0, (global const half*)(block + 208));
    const uint4 words = intel_sub_group_block_read4((global const uint*)block);
    const uint2 tops = intel_sub_group_block_read2((global const uint*)(block + 128));
    // One load for the 16 scales: the same address on every lane. Word 2h holds the scales of parts 0 and 1
    // of half h, word 2h + 1 those of parts 2 and 3.
    const uint4 sc = vload4(0, (global const uint*)(block + 192));
    float sum = 0.0f;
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
      // Parts in the order 0, 2, 1, 3, as the CPU reference and the former loop over (part, upper) add them.
      sum = fma(dot(convert_float4(as_char4(q.x)), a[h][0]), scale.x, sum);
      sum = fma(dot(convert_float4(as_char4(q.z)), a[h][2]), scale.z, sum);
      sum = fma(dot(convert_float4(as_char4(q.y)), a[h][1]), scale.y, sum);
      sum = fma(dot(convert_float4(as_char4(q.w)), a[h][3]), scale.w, sum);
    }
    const float total = sub_group_reduce_add(sum);
    if (lane == 0) gates[stream][local_first + r] = total;
  }
  barrier(CLK_LOCAL_MEM_FENCE);
  const uint id = get_local_id(0);
  if (id < 4 * R) {
    const uint c = c0 + id;
    float sum = 0.0f;
    #pragma unroll
    for (uint s = 0; s < STREAMS; ++s)
      sum += residual[s * width + c] * norms[s] * w[s * width + c] / (1.0f + exp(-gates[s][id]));
    mixed[c] = sum / (float)STREAMS;
  }
}

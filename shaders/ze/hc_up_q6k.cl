// The hyper-connection up projection with the stream mix folded in, for one token. The up matrix is Q6_K,
// one block (256 values) wide, STREAMS * width rows, row s * width + c giving gate[s][c] = dot(row, x).
// mixed[c] = mean over s of normed[s][c] * sigmoid(gate[s][c]), normed[s][c] = residual[s][c] * norms[s] *
// w[s][c] as hc_norm computes it (hc_down_q8 stores norms). Blocks are padded to 212 bytes: 128 bytes of low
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
  // Lanes 0-3 take the first 16 values of each 32, lanes 4-7 the second: scale index + 1.
  const uint is = lane / 4;
  #pragma unroll 2
  for (uint r = 0; r < R; ++r) {
    global const uchar* block = weights + (size_t)(first + r) * 212;
    const float d = vload_half(0, (global const half*)(block + 208));
    const uint4 words = intel_sub_group_block_read4((global const uint*)block);
    const uint2 tops = intel_sub_group_block_read2((global const uint*)(block + 128));
    // One load for the 16 scales: the same address on every lane.
    const uchar16 scales = as_uchar16(vload4(0, (global const uint*)(block + 192)));
    float sum = 0.0f;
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
        sum = fma(dot(convert_float4(convert_int4(q) - 32), a[h][p]), scale, sum);
      }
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

// ze-options:
// The text encoder's heads of 128 into dit_attn's operands (dit_qkv describes the layouts): RMS norm with weight,
// then M-RoPE: positions[token][i][l] is the position of pair 8l + i on its axis, the token's index for plain text.
// RoPE rotates dims p and p + 64; they are stored as dims 2p and 2p + 1, the same for q and k, which leaves their
// dot products as they were. Grid (tokens, query heads): key/value head h is written by the group of query head h,
// for h < kv_heads. Lane l holds pairs 8l..8l + 7. Stateful addressing.
#pragma OPENCL EXTENSION cl_khr_fp16 : enable
#pragma OPENCL EXTENSION cl_intel_subgroups : enable
__attribute__((intel_reqd_sub_group_size(8), reqd_work_group_size(8, 1, 1)))
kernel void text_qkv(global const float* restrict q_in, global const float* restrict k_in, global const float* restrict v_in,
                     global const float* restrict norm_q, global const float* restrict norm_k, global half* restrict q,
                     global half* restrict k, global half* restrict v, uint query_width, uint key_width, uint kv_heads,
                     uint query_tiles, uint key_tiles, float base,
                     global const float* restrict positions) {
  const uint token = get_group_id(0), head = get_group_id(1), lane = get_sub_group_local_id();
  const uint tile = token / 8, row = token % 8;
  float cosine[8], sine[8];
  #pragma unroll
  for (uint i = 0; i < 8; ++i) {
    const float angle = positions[((size_t)token * 8 + i) * 8 + lane] / pow(base, (float)(2 * (lane * 8 + i)) / 128.0f);
    cosine[i] = cos(angle);
    sine[i] = sin(angle);
  }
  #pragma unroll
  for (uint which = 0; which < 2; ++which) {
    if (which && head >= kv_heads) break;
    global const float* in = which ? k_in + (size_t)token * key_width + head * 128
                                   : q_in + (size_t)token * query_width + head * 128;
    global const float* norm = which ? norm_k : norm_q;
    float8 first = vload8(0, in + lane * 8), second = vload8(0, in + 64 + lane * 8);
    const float8 squares = first * first + second * second;
    const float4 s4 = squares.lo + squares.hi;
    const float factor = rsqrt(sub_group_reduce_add(s4.x + s4.y + s4.z + s4.w) / 128.0f + 1e-6f);
    first *= factor * vload8(0, norm + lane * 8);
    second *= factor * vload8(0, norm + 64 + lane * 8);
    float a[8], b[8], values[16];
    vstore8(first, 0, a);
    vstore8(second, 0, b);
    #pragma unroll
    for (uint i = 0; i < 8; ++i) {
      values[2 * i] = cosine[i] * a[i] - sine[i] * b[i];
      values[2 * i + 1] = sine[i] * a[i] + cosine[i] * b[i];
    }
    if (which) {
      vstore_half16_rte(vload16(0, values), 0, k + (((size_t)head * key_tiles + tile) * 8 + lane) * 128 + row * 16);
    } else {
      global half* out = q + (((size_t)head * query_tiles + tile) * 8 + lane) * 128;
      #pragma unroll
      for (uint i = 0; i < 8; ++i) vstore_half2_rte(vload2(i, values), 0, out + (i * 8 + row) * 2);
    }
  }
  if (head >= kv_heads) return;
  global half* out = v + ((size_t)head * (key_tiles / 2) + token / 16) * 16 * 128;
  global const float* from = v_in + (size_t)token * key_width + head * 128;
  #pragma unroll
  for (uint i = 0; i < 16; ++i) {
    const uint c = lane * 16 + i;
    vstore_half_rte(from[c], (size_t)(c / 8) * 128 + (c % 8) * 16 + token % 16, out);
  }
}

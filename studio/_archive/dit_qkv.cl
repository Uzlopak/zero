// ze-options:
// Heads of 128 from the FP32 projections [tokens][heads * 128] to dit_attn's FP16 operands: q and k get their
// RMS norm with weight and the 3-axis RoPE (axes 16, 56, 56, rotating adjacent pairs); v is copied. A token of
// the text prefix is at (t, t, t), one of the image at (text, row - (H - H/2), column - (W - W/2)).
//   q[head][query tile of 8][8 dim groups of 16]: dword i * 8 + l = dims 2i, 2i + 1 of query l (the B operand)
//   k[head][key tile of 8][8 dim groups]: 8 keys by 16 dims (the A operand)
//   v[head][key group of 16][16 channel tiles of 8]: 8 channels by 16 keys (the A operand)
// k and v have key_tiles (even) tiles a head; q has query_tiles. Grid (tokens, heads): lane l holds dims
// 16l..16l + 15, dim group l. Stateful addressing.
#pragma OPENCL EXTENSION cl_khr_fp16 : enable
#pragma OPENCL EXTENSION cl_intel_subgroups : enable
__attribute__((intel_reqd_sub_group_size(8), reqd_work_group_size(8, 1, 1)))
kernel void dit_qkv(global const float* restrict q_in, global const float* restrict k_in, global const float* restrict v_in,
                    global const float* restrict norm_q, global const float* restrict norm_k, global half* restrict q,
                    global half* restrict k, global half* restrict v, uint width, uint query_tiles, uint key_tiles,
                    uint image, uint text, uint rows, uint columns) {
  const uint token = get_group_id(0), head = get_group_id(1), lane = get_sub_group_local_id();
  const size_t from = (size_t)token * width + head * 128;
  // Positions of this token on the three axes.
  float3 position = (float3)((float)token);
  if (image)
    position = (float3)((float)text, (float)((int)(token / columns) - (int)(rows - rows / 2)),
                        (float)((int)(token % columns) - (int)(columns - columns / 2)));
  // The angles of the lane's eight pairs, dims 16l + 2i.
  float cosine[8], sine[8];
  #pragma unroll
  for (uint i = 0; i < 8; ++i) {
    const uint pair = lane * 8 + i;
    const uint axis = pair < 8 ? 0u : pair < 36 ? 1u : 2u;
    const uint first = axis == 0 ? 0u : axis == 1 ? 8u : 36u;
    const float length = axis == 0 ? 16.0f : 56.0f;
    const float along = axis == 0 ? position.x : axis == 1 ? position.y : position.z;
    const float angle = along / pow(10000.0f, (float)(2 * (pair - first)) / length);
    cosine[i] = cos(angle);
    sine[i] = sin(angle);
  }
  const uint tile = token / 8, row = token % 8;
  #pragma unroll
  for (uint which = 0; which < 2; ++which) {
    global const float* in = which ? k_in : q_in;
    float16 a = vload16(0, in + from + lane * 16);
    const float16 squares = a * a;
    const float8 s8 = squares.lo + squares.hi;
    const float4 s4 = s8.lo + s8.hi;
    const float factor = rsqrt(sub_group_reduce_add(s4.x + s4.y + s4.z + s4.w) / 128.0f + 1e-6f);
    a *= factor * vload16(0, (which ? norm_k : norm_q) + lane * 16);
    float values[16];
    vstore16(a, 0, values);
    #pragma unroll
    for (uint i = 0; i < 8; ++i) {
      const float x = values[2 * i], y = values[2 * i + 1];
      values[2 * i] = cosine[i] * x - sine[i] * y;
      values[2 * i + 1] = sine[i] * x + cosine[i] * y;
    }
    if (which) {
      vstore_half16_rte(vload16(0, values), 0, k + (((size_t)head * key_tiles + tile) * 8 + lane) * 128 + row * 16);
    } else {
      global half* out = q + (((size_t)head * query_tiles + tile) * 8 + lane) * 128;
      #pragma unroll
      for (uint i = 0; i < 8; ++i) vstore_half2_rte(vload2(i, values), 0, out + (i * 8 + row) * 2);
    }
  }
  // v: channel c = 16 lane + i is row c % 8 of channel tile c / 8; the token is column t % 16 of key group t / 16.
  global half* out = v + ((size_t)head * (key_tiles / 2) + token / 16) * 16 * 128;
  #pragma unroll
  for (uint i = 0; i < 16; ++i) {
    const uint c = lane * 16 + i;
    vstore_half_rte(v_in[from + c], (size_t)(c / 8) * 128 + (c % 8) * 16 + token % 16, out);
  }
}

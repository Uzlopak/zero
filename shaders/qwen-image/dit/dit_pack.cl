// ze-options:
// FP32 rows x (m tokens of stride values) as INT16 activations of dit_gemm, per token and 32 channels:
// words[0, m16 * blocks): the scale (peak / 32767), [block][token]; then as many of the sum of the 32 integers,
// as floats; then 128 dwords per (token tile of 8, block): the signed high bytes and then the unsigned low bytes,
// each with dword i * 8 + l = channels 4l..4l+3 of token i. m16 is m rounded up to 16; rows past m are zero.
// swiglu: a row is 2k values and channel c is silu(x[c]) * x[k + c].
// Grid (m16, blocks), one subgroup of 8: lane l holds channels 4l..4l+3. Stateful addressing.
#pragma OPENCL EXTENSION cl_intel_subgroups : enable
__attribute__((intel_reqd_sub_group_size(8), reqd_work_group_size(8, 1, 1)))
kernel void dit_pack(global const float* restrict x, global uint* restrict words, uint m, uint k, uint stride, uint swiglu) {
  const uint token = get_group_id(0), block = get_group_id(1), lane = get_sub_group_local_id();
  const uint blocks = k / 32, m16 = (m + 15) / 16 * 16;
  float4 v = (float4)(0.0f);
  if (token < m) {
    const size_t at = (size_t)token * stride + block * 32 + lane * 4;
    v = vload4(0, x + at);
    if (swiglu) v = v * native_recip(1.0f + native_exp(-v)) * vload4(0, x + at + k);
  }
  const float4 a = fabs(v);
  const float peak = sub_group_reduce_max(max(max(a.x, a.y), max(a.z, a.w)));
  const int4 q = convert_int4_rte(v * (peak > 0.0f ? 32767.0f / peak : 0.0f));
  const int sum = sub_group_reduce_add(q.x + q.y + q.z + q.w);
  if (lane == 0) {
    words[(size_t)block * m16 + token] = as_uint(peak * (1.0f / 32767.0f));
    words[((size_t)blocks + block) * m16 + token] = as_uint((float)sum);
  }
  const size_t at = (size_t)2 * m16 * blocks + ((size_t)(token / 8) * blocks + block) * 128 + (token % 8) * 8;
  intel_sub_group_block_write(words + at, as_uint(convert_char4(q >> 8)));
  intel_sub_group_block_write(words + at + 64, as_uint(convert_uchar4(q & 255)));
}

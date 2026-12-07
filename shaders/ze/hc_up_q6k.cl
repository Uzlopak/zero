// The hyper-connection up projection with the stream mix folded in, for one token. The up matrix is Q6_K,
// one block (256 values) wide, STREAMS * width rows, row s * width + c giving gate[s][c] = dot(row, x).
// mixed[c] = mean over s of normed[s][c] * sigmoid(gate[s][c]), normed[s][c] = residual[s][c] * norms[s] *
// w[s][c] as hc_norm computes it (hc_down_q8 stores norms). Blocks are padded to 212 bytes (see
// dense_q6k.cl for the layout and the lane mapping). A group of 8 subgroups of 16 takes the 2R values
// c0 .. c0 + 2R - 1 of every stream: subgroup g takes stream g / 2, values c0 + (g % 2) R + r for
// r < R, one row each, its 16 values of x per lane loaded once; the gates meet in SLM. Grid: width / (2R).
#pragma OPENCL EXTENSION cl_intel_subgroups : enable
#define R 8
#define STREAMS 4
__attribute__((intel_reqd_sub_group_size(16), reqd_work_group_size(128, 1, 1)))
kernel void hc_up_q6k(global const float* restrict x, global const uchar* restrict weights,
                      global const float* restrict residual, global const float* restrict w,
                      global const float* restrict norms, global float* restrict mixed, uint width) {
  local float gates[STREAMS][2 * R];
  const uint group = get_sub_group_id(), lane = get_sub_group_local_id(), stream = group / 2;
  const uint c0 = get_group_id(0) * 2 * R, local_first = (group % 2) * R;
  const uint first = stream * width + c0 + local_first;
  const uint part = lane / 8, at = 4 * (lane % 8);
  float4 a[4];
  #pragma unroll
  for (uint half_ = 0; half_ < 2; ++half_)
    #pragma unroll
    for (uint upper = 0; upper < 2; ++upper)
      a[2 * half_ + upper] = vload4(0, x + half_ * 128 + (part + 2 * upper) * 32 + at);
  #pragma unroll 2
  for (uint r = 0; r < R; ++r) {
    global const uchar* block = weights + (size_t)(first + r) * 212;
    const float d = vload_half(0, (global const half*)(block + 208));
    const uint2 words = intel_sub_group_block_read2((global const uint*)block);
    const uint tops = intel_sub_group_block_read((global const uint*)(block + 128));
    // One load for the 16 scales: the same address on every lane.
    const uchar16 scales = as_uchar16(vload4(0, (global const uint*)(block + 192)));
    float sum = 0.0f;
    #pragma unroll
    for (uint half_ = 0; half_ < 2; ++half_) {
      const uint bits = half_ ? words.y : words.x;
      const uint top = intel_sub_group_shuffle(tops, half_ * 8 + (lane & 7));
      const uint4 low = (uint4)(bits, bits >> 8, bits >> 16, bits >> 24);
      const uint4 pairs = (uint4)(top, top >> 8, top >> 16, top >> 24);
      #pragma unroll
      for (uint upper = 0; upper < 2; ++upper) {
        const uint p = part + 2 * upper;
        const uint4 q = ((upper ? low >> 4 : low) & 15u) | (((pairs >> (2 * p)) & 3u) << 4);
        const float scale = d * (float)as_char(((const uchar*)&scales)[half_ * 8 + p * 2 + at / 16]);
        sum = fma(dot(convert_float4(convert_int4(q) - 32), a[2 * half_ + upper]), scale, sum);
      }
    }
    const float total = sub_group_reduce_add(sum);
    if (lane == 0) gates[stream][local_first + r] = total;
  }
  barrier(CLK_LOCAL_MEM_FENCE);
  const uint id = get_local_id(0);
  if (id < 2 * R) {
    const uint c = c0 + id;
    float sum = 0.0f;
    #pragma unroll
    for (uint s = 0; s < STREAMS; ++s)
      sum += residual[s * width + c] * norms[s] * w[s * width + c] / (1.0f + exp(-gates[s][id]));
    mixed[c] = sum / (float)STREAMS;
  }
}

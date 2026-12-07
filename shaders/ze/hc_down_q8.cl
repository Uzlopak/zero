// hc_down for one token: y[row] = dot(Q8_0 row, x) in FP32, then the hyper-connection epilogue: every
// value times `scale`, rows below `rank` through SiLU. Weights: n rows of k int8, row-major (words);
// scales: n rows of k / 32 halves. A workgroup of 16 subgroups of 8 takes R rows; subgroup s takes the
// 128-value chunks s, s + 16, ... of every row, lane l its values 16l..16l+15 (one 128-byte load of
// weights per row across the subgroup), and the 16 partial sums meet in SLM in subgroup order, so a
// 260-row matrix still fills the GPU. Rows past n repeat the last row and are not stored.
// Grid: (n + R - 1) / R.
#define R 2
#define PARTS 16
__attribute__((intel_reqd_sub_group_size(8), reqd_work_group_size(128, 1, 1)))
kernel void hc_down_q8(global const float* restrict x, global const uint* restrict words, global const half* restrict scales,
                       global float* restrict y, uint k, uint n, uint rank, float scale) {
  local float partial[R][PARTS];
  const uint lane = get_sub_group_local_id(), part = get_sub_group_id(), first = get_group_id(0) * R;
  float sum[R];
  #pragma unroll
  for (uint r = 0; r < R; ++r) sum[r] = 0.0f;
  #pragma nounroll
  for (uint c = part; c < k / 128; c += PARTS) {
    const uint at = c * 128 + lane * 16;
    const float16 a = vload16(0, x + at);
    #pragma unroll
    for (uint r = 0; r < R; ++r) {
      const uint row = min(first + r, n - 1);
      const uint4 w = vload4(0, words + (size_t)row * (k / 4) + at / 4);
      const float s = vload_half((size_t)row * (k / 32) + at / 32, scales);
      float p = dot(convert_float4(as_char4(w.x)), a.s0123);
      p += dot(convert_float4(as_char4(w.y)), a.s4567);
      p += dot(convert_float4(as_char4(w.z)), a.s89ab);
      p += dot(convert_float4(as_char4(w.w)), a.scdef);
      sum[r] = fma(p, s, sum[r]);
    }
  }
  #pragma unroll
  for (uint r = 0; r < R; ++r) {
    const float total = sub_group_reduce_add(sum[r]);
    if (lane == 0) partial[r][part] = total;
  }
  barrier(CLK_LOCAL_MEM_FENCE);
  const uint id = get_local_id(0);
  if (id < R && first + id < n) {
    float total = partial[id][0];
    #pragma unroll
    for (uint p = 1; p < PARTS; ++p) total += partial[id][p];
    const float v = total * scale;
    y[first + id] = first + id < rank ? v / (1.0f + exp(-v)) : v;
  }
}

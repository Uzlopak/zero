// hc_down for one token with the per-stream RMS norm folded in. x is the residual, [STREAMS][width]; its
// normed form would be x[s][i] * r_s * w[s][i] with r_s = rsqrt(sum(x[s]^2) / width + epsilon) (hc_norm).
// r_s is constant over a stream, so y[row] = sum over s of r_s * dot(row segment s, x[s] * w[s]), then the
// epilogue: times `scale`, rows below `rank` through SiLU. Each group loads all of x anyway, so it sums
// the squares itself; group 0 also stores r_s to norms[s] for hc_up_q6k's mix.
// Weights: n rows of STREAMS * width int8, row-major (words); scales: n rows of STREAMS * width / 32 halves.
// A workgroup of 16 subgroups of 8 takes R rows; subgroup p takes the 128-value chunks p, p + 16, ... of
// each stream, lane l its values 16l..16l+15 (one 128-byte load of weights per row across the subgroup),
// and the partial sums meet in SLM in subgroup order. Rows past n repeat the last row and are not stored.
// Grid: (n + R - 1) / R. width is a multiple of 128.
#define R 2
#define PARTS 16
#define STREAMS 4
__attribute__((intel_reqd_sub_group_size(8), reqd_work_group_size(128, 1, 1)))
kernel void hc_down_decode(global const float* restrict x, global const float* restrict w, global const uint* restrict words,
                       global const half* restrict scales, global float* restrict y, global float* restrict norms,
                       uint width, uint n, uint rank, float scale, float epsilon) {
  local float partial[R][STREAMS][PARTS], squares[STREAMS][PARTS];
  const uint lane = get_sub_group_local_id(), part = get_sub_group_id(), first = get_group_id(0) * R;
  const uint k = STREAMS * width;
  float sum[R][STREAMS], square[STREAMS];
  #pragma unroll
  for (uint s = 0; s < STREAMS; ++s) {
    square[s] = 0.0f;
    #pragma unroll
    for (uint r = 0; r < R; ++r) sum[r][s] = 0.0f;
  }
  #pragma unroll
  for (uint s = 0; s < STREAMS; ++s) {
    #pragma nounroll
    for (uint c = part; c < width / 128; c += PARTS) {
      const uint at = s * width + c * 128 + lane * 16;
      const float16 v = vload16(0, x + at), a = v * vload16(0, w + at);
      square[s] += dot(v.s0123, v.s0123) + dot(v.s4567, v.s4567) + dot(v.s89ab, v.s89ab) + dot(v.scdef, v.scdef);
      #pragma unroll
      for (uint r = 0; r < R; ++r) {
        const uint row = min(first + r, n - 1);
        const uint4 q = vload4(0, words + (size_t)row * (k / 4) + at / 4);
        const float d = vload_half((size_t)row * (k / 32) + at / 32, scales);
        float p = dot(convert_float4(as_char4(q.x)), a.s0123);
        p += dot(convert_float4(as_char4(q.y)), a.s4567);
        p += dot(convert_float4(as_char4(q.z)), a.s89ab);
        p += dot(convert_float4(as_char4(q.w)), a.scdef);
        sum[r][s] = fma(p, d, sum[r][s]);
      }
    }
  }
  #pragma unroll
  for (uint s = 0; s < STREAMS; ++s) {
    const float total = sub_group_reduce_add(square[s]);
    if (lane == 0) squares[s][part] = total;
    #pragma unroll
    for (uint r = 0; r < R; ++r) {
      const float dot_ = sub_group_reduce_add(sum[r][s]);
      if (lane == 0) partial[r][s][part] = dot_;
    }
  }
  barrier(CLK_LOCAL_MEM_FENCE);
  const uint id = get_local_id(0);
  if (id < R && first + id < n) {
    float total = 0.0f;
    #pragma unroll
    for (uint s = 0; s < STREAMS; ++s) {
      float sq = 0.0f, d = 0.0f;
      #pragma unroll
      for (uint p = 0; p < PARTS; ++p) {
        sq += squares[s][p];
        d += partial[id][s][p];
      }
      total = fma(d, native_rsqrt(sq / (float)width + epsilon), total);
    }
    const float v = total * scale;
    y[first + id] = first + id < rank ? v / (1.0f + exp(-v)) : v;
  }
  if (get_group_id(0) == 0 && id >= 32 && id < 32 + STREAMS) {
    float sq = 0.0f;
    #pragma unroll
    for (uint p = 0; p < PARTS; ++p) sq += squares[id - 32][p];
    norms[id - 32] = native_rsqrt(sq / (float)width + epsilon);
  }
}

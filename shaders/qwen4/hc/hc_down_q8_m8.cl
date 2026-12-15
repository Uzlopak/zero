// hc_down_q8_m8: hc_down_q8_m for up to 8 tokens (the same expressions in the same order, so each token's result is bit-identical); the verify trunk uses it above 4 tokens.
// hc_down_q8 over m <= 8 tokens (the verify trunk): each row's int8 words and scales are loaded once per chunk
// and multiplied into every token's sums with hc_down_q8's own expressions in its order, so each token's
// results are bit-identical to hc_down_q8 run on it alone. x: m residuals of [STREAMS][width]; y: m rows of
// n; norms: m rows of STREAMS. As hc_down_q8: the per-stream RMS norm is folded in (y[row] = sum over s of
// r_s * dot(row segment s, x[s] * w[s]), r_s = rsqrt(sum(x[s]^2) / width + epsilon)), then the epilogue:
// times `scale`, rows below `rank` through SiLU; group 0 stores each token's r_s to norms.
// Weights: n rows of STREAMS * width int8 (words); scales: n rows of STREAMS * width / 32 halves. A group of
// 16 subgroups of 8 takes R rows; subgroup p the 128-value chunks p, p + 16, ... of each stream, lane l its
// values 16l..16l+15; the partial sums meet in SLM in subgroup order. Grid: (n + R - 1) / R.
#define R 2
#define PARTS 16
#define STREAMS 4
#define TOKENS 8
__attribute__((intel_reqd_sub_group_size(8), reqd_work_group_size(128, 1, 1)))
kernel void hc_down_q8_m8(global const float* restrict x, global const float* restrict w, global const uint* restrict words,
                         global const half* restrict scales, global float* restrict y, global float* restrict norms,
                         uint width, uint n, uint rank, float scale, float epsilon, uint m) {
  // SIMD8 lanes finish adjacent rows. Each reads four consecutive parts, with a four-word stride between lanes.
  local float partial[STREAMS][PARTS / 4][TOKENS][R][4], squares[STREAMS][PARTS / 4][TOKENS][4];
  const uint lane = get_sub_group_local_id(), part = get_sub_group_id(), first = get_group_id(0) * R;
  const uint k = STREAMS * width;
  // Row r's int8 words and FP16 scales (rows past n repeat the last), offset by at / 4 and at / 32 per chunk.
  global const uint* qrow[R];
  global const half* srow[R];
  #pragma unroll
  for (uint r = 0; r < R; ++r) {
    const uint row = min(first + r, n - 1);
    qrow[r] = words + (size_t)row * (k / 4);
    srow[r] = scales + (size_t)row * (k / 32);
  }
  // One or two tokens: every stream's sums stay in registers and meet at the end (hc_down_q8_m's two-token
  // form). Three or four: too many sums for that, so each stream's go to SLM as soon as they are final.
  if (m <= 2) {
    // A single token reads its own residual twice: the second sums are computed and dropped.
    global const float* second = x + (size_t)(m > 1) * k;
    float sum[2][R][STREAMS], square[2][STREAMS];
    #pragma unroll
    for (uint t = 0; t < 2; ++t)
      #pragma unroll
      for (uint s = 0; s < STREAMS; ++s) {
        square[t][s] = 0.0f;
        #pragma unroll
        for (uint r = 0; r < R; ++r) sum[t][r][s] = 0.0f;
      }
    #pragma unroll
    for (uint s = 0; s < STREAMS; ++s) {
      // at: this lane's 16 values of chunk c of stream s; it steps by PARTS chunks.
      uint at = s * width + part * 128 + lane * 16;
      #pragma nounroll
      for (uint c = part; c < width / 128; c += PARTS, at += PARTS * 128) {
        uint4 q[R];
        float d[R];
        #pragma unroll
        for (uint r = 0; r < R; ++r) {
          q[r] = vload4(0, qrow[r] + at / 4);
          d[r] = vload_half(at / 32, srow[r]);
        }
        const float16 norm = vload16(0, w + at);
        // Both tokens' values, loaded before either is used.
        const float16 values[2] = {vload16(0, x + at), vload16(0, second + at)};
        #pragma unroll
        for (uint t = 0; t < 2; ++t) {
          const float16 v = values[t], a = v * norm;
          square[t][s] += dot(v.s0123, v.s0123) + dot(v.s4567, v.s4567) + dot(v.s89ab, v.s89ab) + dot(v.scdef, v.scdef);
          #pragma unroll
          for (uint r = 0; r < R; ++r) {
            float p = dot(convert_float4(as_char4(q[r].x)), a.s0123);
            p += dot(convert_float4(as_char4(q[r].y)), a.s4567);
            p += dot(convert_float4(as_char4(q[r].z)), a.s89ab);
            p += dot(convert_float4(as_char4(q[r].w)), a.scdef);
            sum[t][r][s] = fma(p, d[r], sum[t][r][s]);
          }
        }
      }
    }
    #pragma unroll
    for (uint t = 0; t < 2; ++t) {
      if (t >= m) break;
      #pragma unroll
      for (uint s = 0; s < STREAMS; ++s) {
        const float total = sub_group_reduce_add(square[t][s]);
        if (lane == 0) squares[s][part / 4][t][part % 4] = total;
        #pragma unroll
        for (uint r = 0; r < R; ++r) {
          const float dot_ = sub_group_reduce_add(sum[t][r][s]);
          if (lane == 0) partial[s][part / 4][t][r][part % 4] = dot_;
        }
      }
    }
  } else {
    // A stream's sums are final once its chunks are done: they go to SLM then, so only one stream's are held.
    #pragma unroll
    for (uint s = 0; s < STREAMS; ++s) {
      float sum[TOKENS][R], square[TOKENS];
      #pragma unroll
      for (uint t = 0; t < TOKENS; ++t) {
        square[t] = 0.0f;
        #pragma unroll
        for (uint r = 0; r < R; ++r) sum[t][r] = 0.0f;
      }
      // The chunks of stream s for TT tokens: a token past m reads the last one again and its sums are dropped.
  #define CHUNKS(TT)                                                                                              \
      uint at = s * width + part * 128 + lane * 16;                                                               \
      _Pragma("nounroll")                                                                                         \
      for (uint c = part; c < width / 128; c += PARTS, at += PARTS * 128) {                                       \
        uint4 q[R];                                                                                               \
        float d[R];                                                                                               \
        _Pragma("unroll")                                                                                         \
        for (uint r = 0; r < R; ++r) {                                                                            \
          q[r] = vload4(0, qrow[r] + at / 4);                                                                     \
          d[r] = vload_half(at / 32, srow[r]);                                                                    \
        }                                                                                                         \
        const float16 norm = vload16(0, w + at);                                                                  \
        _Pragma("unroll")                                                                                         \
        for (uint t = 0; t < TT; ++t) {                                                                           \
          const float16 v = vload16(0, x + (size_t)min(t, m - 1) * k + at), a = v * norm;                        \
          square[t] += dot(v.s0123, v.s0123) + dot(v.s4567, v.s4567) + dot(v.s89ab, v.s89ab) + dot(v.scdef, v.scdef); \
          _Pragma("unroll")                                                                                       \
          for (uint r = 0; r < R; ++r) {                                                                          \
            float p = dot(convert_float4(as_char4(q[r].x)), a.s0123);                                             \
            p += dot(convert_float4(as_char4(q[r].y)), a.s4567);                                                  \
            p += dot(convert_float4(as_char4(q[r].z)), a.s89ab);                                                  \
            p += dot(convert_float4(as_char4(q[r].w)), a.scdef);                                                  \
            sum[t][r] = fma(p, d[r], sum[t][r]);                                                                  \
          }                                                                                                       \
        }                                                                                                         \
      }
      // The chunk loop for exactly the tokens there are: its cost is about 1.3 ms per token, so a wider loop than m is wasted.
      if (m <= 4) { CHUNKS(4) }
      else if (m == 5) { CHUNKS(5) }
      else if (m == 6) { CHUNKS(6) }
      else if (m == 7) { CHUNKS(7) }
      else { CHUNKS(TOKENS) }
  #undef CHUNKS
      #pragma unroll
      for (uint t = 0; t < TOKENS; ++t) {
        if (t >= m) break;
        const float total = sub_group_reduce_add(square[t]);
        if (lane == 0) squares[s][part / 4][t][part % 4] = total;
        #pragma unroll
        for (uint r = 0; r < R; ++r) {
          const float dot_ = sub_group_reduce_add(sum[t][r]);
          if (lane == 0) partial[s][part / 4][t][r][part % 4] = dot_;
        }
      }
    }
  }
  barrier(CLK_LOCAL_MEM_FENCE);
  // Items t * R + r finish row first + r of token t; items 64 + t * STREAMS + s of group 0 store norms.
  const uint id = get_local_id(0), t = id / R, r = id % R;
  if (t < m && first + r < n) {
    float total = 0.0f;
    #pragma unroll
    for (uint s = 0; s < STREAMS; ++s) {
      float sq = 0.0f, d = 0.0f;
      #pragma unroll
      for (uint p = 0; p < PARTS; ++p) {
        sq += squares[s][p / 4][t][p % 4];
        d += partial[s][p / 4][t][r][p % 4];
      }
      total = fma(d, native_rsqrt(sq / (float)width + epsilon), total);
    }
    const float v = total * scale;
    y[(size_t)t * n + first + r] = first + r < rank ? v / (1.0f + exp(-v)) : v;
  }
  const uint nt = (id - 64) / STREAMS, ns = (id - 64) % STREAMS;
  if (get_group_id(0) == 0 && id >= 64 && nt < m) {
    float sq = 0.0f;
    #pragma unroll
    for (uint p = 0; p < PARTS; ++p) sq += squares[ns][p / 4][nt][p % 4];
    norms[nt * STREAMS + ns] = native_rsqrt(sq / (float)width + epsilon);
  }
}

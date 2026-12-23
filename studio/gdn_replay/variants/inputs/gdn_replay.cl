// gdn that first applies what gdn_accept would: the state gets the pending[1] accepted tokens of the last deferred run (its x,
// alpha and deltas) and is stored, then the step[1] new tokens run as in gdn. One state load a round instead of two.
// With no new tokens it only settles the state.
// Gated delta rule. State [value head][value row][key column]; rows are independent. One subgroup of 8 owns four adjacent
// rows for all tokens and shares the gates, K and Q: lane L holds the float4 words L, L+8, L+16, L+24 of a row's 128 columns.
// 128 work-items per group = 16 subgroups = 64 rows; grid (128 / 64, value heads). flags bit 1 defers the state write and
// records the deltas (gdn_accept applies the accepted tokens). Lowered as: exp(x) = exp2(x * log2 e),
// log(x) = log2(x) * ln 2, sigmoid(r) = rcp(1 + exp2(-r * log2 e)). step = {position, tokens, epsilon, rope_base}.
// Sum over the 8 lanes of a subgroup: ((a0+a1)+(a2+a3)) + ((a4+a5)+(a6+a7)).
#define ROWS 4
float sum8(float v) {
  float a[8];
  for (uint l = 0; l < 8; ++l) a[l] = intel_sub_group_shuffle(v, l);
  return ((a[0] + a[1]) + (a[2] + a[3])) + ((a[4] + a[5]) + (a[6] + a[7]));
}
// The chain accumulates dot(s0,k0)+dot(s1,k1)+dot(s2,k2)+dot(s3,k3) as one chain of 16 fused multiply-adds,
// starting from the last component of word 1 and running word 1, 0, 2, 3, each from .w down to .x.
float chain(float4 s0, float4 s1, float4 s2, float4 s3, float4 k0, float4 k1, float4 k2, float4 k3) {
  float acc = s1.w * k1.w;
  acc = fma(s1.z, k1.z, acc); acc = fma(s1.y, k1.y, acc); acc = fma(s1.x, k1.x, acc);
  acc = fma(s0.w, k0.w, acc); acc = fma(s0.z, k0.z, acc); acc = fma(s0.y, k0.y, acc); acc = fma(s0.x, k0.x, acc);
  acc = fma(s2.w, k2.w, acc); acc = fma(s2.z, k2.z, acc); acc = fma(s2.y, k2.y, acc); acc = fma(s2.x, k2.x, acc);
  acc = fma(s3.w, k3.w, acc); acc = fma(s3.z, k3.z, acc); acc = fma(s3.y, k3.y, acc); acc = fma(s3.x, k3.x, acc);
  return acc;
}
// tokens == 0 leaves before the state is read.
__attribute__((intel_reqd_sub_group_size(8), reqd_work_group_size(128, 1, 1)))
kernel void gdn_replay(global const float4* x4, global const float* dt, global const float* a, global float* y, global float4* state4,
                global const float* alpha, global const float* beta, global float* deltas, global const uint* step,
                uint heads, uint key_heads, uint flags, global const float4* px4, global const float* palpha,
                global const float* pdeltas, global const uint* pending) {
  const uint tokens = step[1];
  const uint owed = pending[1];
  if (tokens == 0 && owed == 0) return;
  const uint head = get_group_id(1), lane = get_sub_group_local_id();
  const uint row = head * 128 + (get_group_id(0) * 16 + get_sub_group_id()) * ROWS;
  const uint channels4 = (2 * key_heads + heads) * 128 / 4;
  float4 s[ROWS][4];
  for (uint r = 0; r < ROWS; ++r)
    for (uint j = 0; j < 4; ++j) s[r][j] = state4[(row + r) * 32 + lane + 8 * j];
  const float scale = 0.0883883461f, rate = a[head], bias = dt[head];  // 1 / sqrt(128)
  const bool deferred = (flags & 2) != 0;
  // The accepted tokens of the last deferred run, as gdn_accept applies them.
  #pragma nounroll
  for (uint t = 0; t < owed; ++t) {
    const uint kat = t * channels4 + (head % key_heads) * 32 + lane + key_heads * 32;
    const float4 k0 = px4[kat], k1 = px4[kat + 8], k2 = px4[kat + 16], k3 = px4[kat + 24];
    const float biased = palpha[t * heads + head] + bias;
    const float e = native_exp2(biased * 1.44269504f), d = (1.0f + e) - 1.0f;
    const float softplus = biased > 20.0f ? biased : (d == 0.0f ? e : native_log2(1.0f + e) * e * native_recip(d)) * 0.693147182f;
    const float decay = native_exp2((softplus * 1.44269504f) * rate);
    for (uint r = 0; r < ROWS; ++r) {
      const float delta = pdeltas[t * heads * 128 + row + r];
      s[r][0] = fma(k0, (float4)(delta), s[r][0] * decay); s[r][1] = fma(k1, (float4)(delta), s[r][1] * decay);
      s[r][2] = fma(k2, (float4)(delta), s[r][2] * decay); s[r][3] = fma(k3, (float4)(delta), s[r][3] * decay);
    }
  }
  if (owed)
    for (uint r = 0; r < ROWS; ++r)
      for (uint j = 0; j < 4; ++j) state4[(row + r) * 32 + lane + 8 * j] = s[r][j];
  #pragma nounroll
  for (uint t = 0; t < tokens; ++t) {
    const uint at = t * channels4 + (head % key_heads) * 32 + lane, kat = at + key_heads * 32;
    const float4 k0 = x4[kat], k1 = x4[kat + 8], k2 = x4[kat + 16], k3 = x4[kat + 24];
    const float4 q0 = x4[at], q1 = x4[at + 8], q2 = x4[at + 16], q3 = x4[at + 24];
    global const float* values = (global const float*)(x4 + t * channels4) + 2 * key_heads * 128 + row;
    const float biased = alpha[t * heads + head] + bias, raw = beta[t * heads + head];
    // log1p(e) = log(1 + e) * e / ((1 + e) - 1): the digits lost in 1 + e cancel.
    const float e = native_exp2(biased * 1.44269504f), d = (1.0f + e) - 1.0f;
    const float softplus = biased > 20.0f ? biased : (d == 0.0f ? e : native_log2(1.0f + e) * e * native_recip(d)) * 0.693147182f;
    const float decay = native_exp2((softplus * 1.44269504f) * rate), gate = native_recip(1.0f + native_exp2(raw * -1.44269504f));
    #pragma unroll
    for (uint r = 0; r < ROWS; ++r) {
      const uint out = t * heads * 128 + row + r;
      const float product = sum8(chain(s[r][0], s[r][1], s[r][2], s[r][3], k0, k1, k2, k3));
      const float delta = fma(-decay, product, values[r]) * gate;
      if (deferred && lane == 0) deltas[out] = delta;
      s[r][0] = fma(k0, (float4)(delta), s[r][0] * decay); s[r][1] = fma(k1, (float4)(delta), s[r][1] * decay);
      s[r][2] = fma(k2, (float4)(delta), s[r][2] * decay); s[r][3] = fma(k3, (float4)(delta), s[r][3] * decay);
      const float answer = sum8(chain(s[r][0], s[r][1], s[r][2], s[r][3], q0, q1, q2, q3));
      if (lane == 0) y[out] = answer * scale;
    }
  }
  if (!deferred)
    for (uint r = 0; r < ROWS; ++r)
      for (uint j = 0; j < 4; ++j) state4[(row + r) * 32 + lane + 8 * j] = s[r][j];
}

// The delta nets of a verify pass, whose tokens may still be rejected. The kernel first applies the accepted tokens of the
// pass before (pending = {count, half}) to the state and stores it, then runs the step[1] new tokens as gdn does, without
// storing their state. What accepting them takes goes into the other half of `log`: [half][token 0-7][head][272 floats],
// 128 of the key in register order (component c of float4 word lane + 8j at 32j + 8c + lane), 128 deltas, the decay, padding.
// step[1] == 0 only settles the state.
// Gated delta rule. State [value head][value row][key column]; rows are independent. One subgroup of 8 owns four adjacent
// rows for all tokens and shares the gates, K and Q: lane L holds the float4 words L, L+8, L+16, L+24 of a row's 128 columns.
// 16 subgroups of 4 rows a group, grid (128 / 64, value heads). exp(x) = exp2(x * log2 e),
// log(x) = log2(x) * ln 2, sigmoid(r) = rcp(1 + exp2(-r * log2 e)). step = {position, tokens, epsilon, rope_base}.
// Sum over the 8 lanes of a subgroup: ((a0+a1)+(a2+a3)) + ((a4+a5)+(a6+a7)).
#define ROWS 4
#define LOG 272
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
// Nothing pending and no tokens: leaves before the state is read.
__attribute__((intel_reqd_sub_group_size(8), reqd_work_group_size(128, 1, 1)))
kernel void gdn_replay(global const float4* x4, global const float* dt, global const float* a, global float* y, global float4* state4,
                global const float* alpha, global const float* beta, global float* log, global const uint* step,
                global const uint* pending, uint heads, uint key_heads) {
  const uint tokens = step[1];
  const uint owed = pending[0], side = pending[1];
  if (tokens == 0 && owed == 0) return;
  const uint head = get_group_id(1), lane = get_sub_group_local_id();
  const uint row = head * 128 + (get_group_id(0) * 16 + get_sub_group_id()) * ROWS;
  const uint channels4 = (2 * key_heads + heads) * 128 / 4;
  float4 s[ROWS][4];
  for (uint r = 0; r < ROWS; ++r)
    for (uint j = 0; j < 4; ++j) s[r][j] = state4[(row + r) * 32 + lane + 8 * j];
  const float scale = 0.0883883461f, rate = a[head], bias = dt[head];  // 1 / sqrt(128)
  const uint stride = heads * LOG, part = row % 128;
  global float* old = log + side * 8 * stride + head * LOG;
  global float* record = log + (1 - side) * 8 * stride + head * LOG;
  // The accepted tokens of the last run: s = fma(k, delta, s * decay), as its own loop computed them.
  #pragma nounroll
  for (uint t = 0; t < owed; ++t, old += stride) {
    const float decay = old[256];
    for (uint r = 0; r < ROWS; ++r)
      for (uint j = 0; j < 4; ++j) {
        const float4 k = (float4)(old[32 * j + lane], old[32 * j + 8 + lane], old[32 * j + 16 + lane], old[32 * j + 24 + lane]);
        s[r][j] = fma(k, (float4)(old[128 + part + r]), s[r][j] * decay);
      }
  }
  if (owed)
    for (uint r = 0; r < ROWS; ++r)
      for (uint j = 0; j < 4; ++j) state4[(row + r) * 32 + lane + 8 * j] = s[r][j];
  #pragma nounroll
  for (uint t = 0; t < tokens; ++t, record += stride) {
    const uint at = t * channels4 + (head % key_heads) * 32 + lane, kat = at + key_heads * 32;
    const float4 k0 = x4[kat], k1 = x4[kat + 8], k2 = x4[kat + 16], k3 = x4[kat + 24];
    const float4 q0 = x4[at], q1 = x4[at + 8], q2 = x4[at + 16], q3 = x4[at + 24];
    global const float* values = (global const float*)(x4 + t * channels4) + 2 * key_heads * 128 + row;
    const float biased = alpha[t * heads + head] + bias, raw = beta[t * heads + head];
    // log1p(e) = log(1 + e) * e / ((1 + e) - 1): the digits lost in 1 + e cancel.
    const float e = native_exp2(biased * 1.44269504f), d = (1.0f + e) - 1.0f;
    const float softplus = biased > 20.0f ? biased : (d == 0.0f ? e : native_log2(1.0f + e) * e * native_recip(d)) * 0.693147182f;
    const float decay = native_exp2((softplus * 1.44269504f) * rate), gate = native_recip(1.0f + native_exp2(raw * -1.44269504f));
    if (part == 0) {
      const float4 k[4] = {k0, k1, k2, k3};
      for (uint j = 0; j < 4; ++j) {
        record[32 * j + lane] = k[j].x; record[32 * j + 8 + lane] = k[j].y;
        record[32 * j + 16 + lane] = k[j].z; record[32 * j + 24 + lane] = k[j].w;
      }
      if (lane == 0) record[256] = decay;
    }
    #pragma unroll
    for (uint r = 0; r < ROWS; ++r) {
      const uint out = t * heads * 128 + row + r;
      const float product = sum8(chain(s[r][0], s[r][1], s[r][2], s[r][3], k0, k1, k2, k3));
      const float delta = fma(-decay, product, values[r]) * gate;
      if (lane == 0) record[128 + part + r] = delta;
      s[r][0] = fma(k0, (float4)(delta), s[r][0] * decay); s[r][1] = fma(k1, (float4)(delta), s[r][1] * decay);
      s[r][2] = fma(k2, (float4)(delta), s[r][2] * decay); s[r][3] = fma(k3, (float4)(delta), s[r][3] * decay);
      const float answer = sum8(chain(s[r][0], s[r][1], s[r][2], s[r][3], q0, q1, q2, q3));
      if (lane == 0) y[out] = answer * scale;
    }
  }
}

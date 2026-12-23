// ze-options:
// Fixed prefill shape. All surfaces are smaller than 4 GiB. One native
// SIMD8 subgroup per eight value rows, 16 subgroups per head, grid (1,32).
// The float4 order and the subgroup reduction match the gdn kernel.
float product(const float4 s[4], const float4 v[4]) {
  const uint order[4] = {1, 0, 2, 3};
  float acc = s[1].w * v[1].w;
  #pragma unroll
  for (uint j = 0; j < 4; ++j) {
    const uint i = order[j];
    if (j) acc = fma(s[i].w, v[i].w, acc);
    acc = fma(s[i].z, v[i].z, acc);
    acc = fma(s[i].y, v[i].y, acc);
    acc = fma(s[i].x, v[i].x, acc);
  }
  float a[8];
  #pragma unroll
  for (uint l = 0; l < 8; ++l) a[l] = intel_sub_group_shuffle(acc, l);
  return ((a[0] + a[1]) + (a[2] + a[3])) + ((a[4] + a[5]) + (a[6] + a[7]));
}

__attribute__((intel_reqd_sub_group_size(8), reqd_work_group_size(128, 1, 1)))
kernel void gdn_prefill(global const float4* x4, global const float* dt, global const float* a,
                        global float* y, global float4* state4, global const float* alpha,
                        global const float* beta, global const uint* step) {
  const uint tokens = step[1];
  if (!tokens) return;
  const uint head = get_group_id(1), lane = get_sub_group_local_id();
  const uint row = head * 128 + get_group_id(0) * 128 + 8 * get_sub_group_id();
  float4 s[8][4];
  for (uint r = 0; r < 8; ++r)
    for (uint j = 0; j < 4; ++j) s[r][j] = state4[(row + r) * 32 + lane + 8 * j];
  #pragma nounroll
  for (uint t = 0; t < tokens; ++t) {
    float4 q[4], k[4];
    const uint at = t * 2048 + (head % 16) * 32 + lane;
    for (uint j = 0; j < 4; ++j) {
      q[j] = x4[at + 8 * j];
      k[j] = x4[at + 512 + 8 * j];
    }
    const float biased = alpha[t * 32 + head] + dt[head];
    // log1p(e) = log(1 + e) * e / ((1 + e) - 1): the digits lost in 1 + e cancel.
    const float e = native_exp2(biased * 1.44269504f), d = (1.f + e) - 1.f;
    const float softplus = biased > 20.f ? biased :
        (d == 0.f ? e : native_log2(1.f + e) * e * native_recip(d)) * 0.693147182f;
    const float decay = native_exp2((softplus * 1.44269504f) * a[head]);
    const float gate = native_recip(1.f + native_exp2(beta[t * 32 + head] * -1.44269504f));
    #pragma unroll
    for (uint r = 0; r < 8; ++r) {
      const float value = ((global const float*)x4)[t * 8192 + 4096 + row + r];
      const float delta = fma(-decay, product(s[r], k), value) * gate;
      for (uint j = 0; j < 4; ++j) s[r][j] = fma(k[j], (float4)(delta), s[r][j] * decay);
      const float answer = product(s[r], q);
      if (!lane) y[t * 4096 + row + r] = answer * 0.0883883461f;
    }
  }
  for (uint r = 0; r < 8; ++r)
    for (uint j = 0; j < 4; ++j) state4[(row + r) * 32 + lane + 8 * j] = s[r][j];
}

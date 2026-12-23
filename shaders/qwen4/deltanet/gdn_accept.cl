// Applies the first step.tokens updates of a deferred gdn run (flags 2) with gdn's own expressions and lane
// layout, so the state is bit-identical to running gdn on the accepted tokens without deferring.
// State [value head][value row][key column]: one subgroup of 8
// owns a row, lane L the float4 words L, L+8, L+16, L+24 of its 128 columns; 16 rows per group of 128, grid
// (128 / 16, value heads). x: the conv output gdn read ([token][channels], keys after the key_heads queries);
// deltas: [token][head][row] as gdn recorded them. step = {position, tokens, epsilon, rope_base}.
// tokens == 0 leaves before the state is read; the key words, alpha and delta step by one token's stride.
__attribute__((intel_reqd_sub_group_size(8), reqd_work_group_size(128, 1, 1)))
kernel void gdn_accept(global const float4* x4, global const float* dt, global const float* a, global float4* state4,
                       global const float* alpha, global const float* deltas, global const uint* step, uint heads,
                       uint key_heads) {
  const uint tokens = step[1];
  if (tokens == 0) return;
  const uint head = get_group_id(1), row = get_group_id(0) * 16 + get_sub_group_id(), lane = get_sub_group_local_id();
  const uint channels4 = (2 * key_heads + heads) * 128 / 4;
  uint kat = (head % key_heads) * 32 + lane + key_heads * 32;
  global const float* alpha_at = alpha + head;
  global const float* delta_at = deltas + head * 128 + row;
  const uint base4 = (head * 128 + row) * 32 + lane;
  float4 s0 = state4[base4], s1 = state4[base4 + 8], s2 = state4[base4 + 16], s3 = state4[base4 + 24];
  const float rate = a[head], bias = dt[head];
  #pragma nounroll
  for (uint t = 0; t < tokens; ++t, kat += channels4, alpha_at += heads, delta_at += heads * 128) {
    const float4 k0 = x4[kat], k1 = x4[kat + 8], k2 = x4[kat + 16], k3 = x4[kat + 24];
    const float biased = *alpha_at + bias;
    // log1p(e) = log(1 + e) * e / ((1 + e) - 1): the digits lost in 1 + e cancel.
    const float e = native_exp2(biased * 1.44269504f), d = (1.0f + e) - 1.0f;
    const float softplus = biased > 20.0f ? biased : (d == 0.0f ? e : native_log2(1.0f + e) * e * native_recip(d)) * 0.693147182f;
    const float decay = native_exp2((softplus * 1.44269504f) * rate), delta = *delta_at;
    s0 = fma(k0, (float4)(delta), s0 * decay); s1 = fma(k1, (float4)(delta), s1 * decay);
    s2 = fma(k2, (float4)(delta), s2 * decay); s3 = fma(k3, (float4)(delta), s3 * decay);
  }
  state4[base4] = s0; state4[base4 + 8] = s1; state4[base4 + 16] = s2; state4[base4 + 24] = s3;
}

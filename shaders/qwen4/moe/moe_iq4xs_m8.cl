// moe_iq4xs_m8: moe_iq4xs_m for up to 8 tokens (the same expressions in the same order, so each token's result is bit-identical); the verify trunk uses it above 4 tokens.
// moe_iq4xs over m <= 8 tokens in one dispatch (the verify trunk): act[t][slot][r] = silu(gate_e[r] . x[t]) *
// (up_e[r] . x[t]) with e = routes[t][slot]. Grid (n / 32, m * used), 32 work-items; group y is token
// y / used's slot y % used. An expert several tokens route to is computed by the group of the first of them,
// for all of them, from one read of its weights; the others' groups for it leave (consecutive tokens share
// about 3.5 of 8 experts). Each 32-weight sub-block is decoded once, then each token's sums take it in
// moe_iq4xs's order, so every result is bit-identical to moe_iq4xs on that token alone. x: m rows of k;
// routes: m rows of 2 * used words (the expert ids, then the weights). One subgroup computes eight rows,
// lane = row; x is loaded per token and sub-block, the same for every lane.
// Each 32-row strip has four SIMD8 headers per K block, then four sets of
// 64-channel panels, one 256-byte panel per subgroup in each set.
// Bytes 0,2 pair adjacent low-plane indices, bytes 1,3 the corresponding high-plane indices.
// pairs[byte] holds the two codebook values of a byte as FP32 (2 KB of SLM; they are integers), so one
// 8-byte SLM gather decodes two weights with no conversion.
// SiLU as swiglu.cl lowers it: g * rcp(1 + exp2(-g * log2 e)).
#pragma OPENCL EXTENSION cl_intel_subgroups : enable
#pragma OPENCL EXTENSION cl_intel_subgroups_short : enable
#pragma OPENCL EXTENSION cl_khr_fp16 : enable

// The 16 codebook values as int8, four to a word.
float codebook(uint i) {
  const uint word = i < 4 ? 0xBFAD9881u : i < 8 ? 0xF6EADDCFu : i < 12 ? 0x26190D01u : 0x71594535u;
  return (float)(as_int(word << (24u - 8u * (i & 3u))) >> 24);
}

// The 32 weights (as 16 codebook pairs) of sub-block j of the lane's row in one group block, decoded once.
void decode(global const uchar* block, local const float2* pairs, uint j, uint h, float2 e[16]) {
  const uint4 raw = intel_sub_group_block_read4((global const uint*)(block + 256 + h * 192 + (j / 2) * 1024 + (j % 2) * 128));
  // The assembly instead reads the decoded pairs in this order directly.
  const uint4 delta = (raw ^ (raw >> 4)) & 0x00F000F0u;
  const uint4 alternating = raw ^ delta ^ (delta << 4);
  #pragma unroll
  for (uint w = 0; w < 4; ++w)
    #pragma unroll
    for (uint b = 0; b < 4; ++b) e[4 * w + b] = pairs[(alternating[w] >> (8 * b)) & 255u];
}

// One token's sum over the decoded sub-block, in moe_iq4xs's order: value t then t + 16.
float dot32(const float2 e[16], const float xs[32]) {
  float sum = 0.0f;
  #pragma unroll
  for (uint i = 0; i < 16; ++i) {
    sum = fma(e[i].x, xs[i], sum);
    sum = fma(e[i].y, xs[16 + i], sum);
  }
  return sum;
}

// The 6-bit scale of sub-block j, less 32, from the high and low scale bits.
int scale_of(uint high, uint low, uint j) {
  return (int)(((low >> (4 * j)) & 15u) | (((high >> (2 * j)) & 3u) << 4)) - 32;
}

#define TOKENS 8
__attribute__((intel_reqd_sub_group_size(8), reqd_work_group_size(32, 1, 1)))
kernel void moe_iq4xs_m8(global const float* x, global const uchar* gate, global const uchar* up,
                        global const uint* routes, global float* act, uint k, uint n, uint used, uint m) {
  local float2 pairs[256];
  for (uint e = get_local_id(0); e < 256; e += 32) pairs[e] = (float2)(codebook(e & 15u), codebook(e >> 4));
  barrier(CLK_LOCAL_MEM_FENCE);
  const uint first = get_group_id(0) * 32 + get_sub_group_id() * 8, lane = get_sub_group_local_id();
  if (first >= n) return;
  const uint slot = get_group_id(1), t = slot / used, own = slot % used;
  const uint expert = routes[t * 2 * used + own];
  // The group of the first token routing to the expert computes it for every token that does; in[c] is the
  // c-th such token's output row (token * used + its slot), all uniform. A token's experts are distinct
  // (top-k), so another token matches at most once: its route words are compared eight at a time, one per
  // lane, and the subgroup minimum is the matching slot. in[] and xs_at[] are written by constant index, so
  // they stay in registers.
  bool earlier = false;
  uint count = 1, in[TOKENS] = {slot, 0, 0, 0};
  global const float* xs_at[TOKENS] = {x + (size_t)t * k, x, x, x};
  for (uint u = 0; u < m; ++u) {
    if (u == t) continue;
    uint match = ~0u;
    for (uint i = lane; i - lane < used; i += 8)
      if (i < used && routes[u * 2 * used + i] == expert) match = i;
    match = sub_group_reduce_min(match);
    if (match == ~0u) continue;
    if (u < t) {
      earlier = true;
      continue;
    }
    #pragma unroll
    for (uint c = 1; c < TOKENS; ++c)
      if (c == count) {
        in[c] = u * used + match;
        xs_at[c] = x + (size_t)u * k;
      }
    ++count;
  }
  if (earlier) return;
  const uint blocks = k / 256;
  const size_t group = ((size_t)expert * n + first) / 8;
  const size_t offset = (group / 4) * blocks * 4352 + (group % 4) * 64;
  global const uchar* g = gate + offset;
  global const uchar* u = up + offset;
  float gs[TOKENS] = {0.0f, 0.0f, 0.0f, 0.0f}, us[TOKENS] = {0.0f, 0.0f, 0.0f, 0.0f};
  #pragma nounroll
  for (uint b = 0; b < blocks; ++b, g += 4352, u += 4352) {
    // One block read per matrix for d, h and l: lane i gets header dword i (d pairs for i < 4, h pairs above) and l[i].
    // Row lane takes d and h from dword lane / 2 and 4 + lane / 2, its half by lane parity.
    const uint2 gw = intel_sub_group_block_read2((global const uint*)g), uw = intel_sub_group_block_read2((global const uint*)u);
    const uint gdw = intel_sub_group_shuffle(gw.x, lane / 2), ghw = intel_sub_group_shuffle(gw.x, 4 + lane / 2);
    const uint udw = intel_sub_group_shuffle(uw.x, lane / 2), uhw = intel_sub_group_shuffle(uw.x, 4 + lane / 2);
    const uint half_shift = 16 * (lane & 1);
    const float gd = convert_float(as_half((ushort)(gdw >> half_shift))), ud = convert_float(as_half((ushort)(udw >> half_shift)));
    const uint gh = (ghw >> half_shift) & 0xFFFFu, uh = (uhw >> half_shift) & 0xFFFFu, gl = gw.y, ul = uw.y;
    #pragma nounroll
    for (uint j = 0; j < 8; ++j) {
      float2 ge[16], ue[16];
      decode(g, pairs, j, group % 4, ge);
      decode(u, pairs, j, group % 4, ue);
      const float gstep = gd * (float)scale_of(gh, gl, j), ustep = ud * (float)scale_of(uh, ul, j);
      #pragma unroll
      for (uint c = 0; c < TOKENS; ++c) {
        if (c >= count) break;
        float xs[32];
        #pragma unroll
        for (uint i = 0; i < 8; ++i) vstore4(vload4(0, xs_at[c] + b * 256 + j * 32 + 4 * i), i, xs);
        gs[c] = fma(dot32(ge, xs), gstep, gs[c]);
        us[c] = fma(dot32(ue, xs), ustep, us[c]);
      }
    }
  }
  #pragma unroll
  for (uint c = 0; c < TOKENS; ++c) {
    if (c >= count) break;
    const float ga = gs[c], ua = us[c];
    act[(size_t)in[c] * n + first + lane] = ga * native_recip(1.0f + native_exp2(-ga * 1.44269504f)) * ua;
  }
}

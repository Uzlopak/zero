// moe_iq4xs over m <= 4 tokens in one dispatch (the verify trunk): act[t][slot][r] = silu(gate_e[r] . x[t]) *
// (up_e[r] . x[t]) with e = routes[t][slot]. Grid (n / 128, m * used), 128 work-items; group y is token
// y / used's slot y % used. An expert several tokens route to is computed by the group of the first of them,
// for all of them, from one read of its weights; the others' groups for it leave (consecutive tokens share
// about 3.5 of 8 experts). Each 32-weight sub-block is decoded once, then each token's sums take it in
// moe_iq4xs's order, so every result is bit-identical to moe_iq4xs on that token alone. x: m rows of k;
// routes: m rows of 2 * used words (the expert ids, then the weights). One subgroup computes eight rows,
// lane = row; x is loaded per token and sub-block, the same for every lane.
// weights: experts matrices of n rows interleaved in groups of eight (qwen4_ze_interleave_iq4xs): per
// group and 256-value block, 1088 bytes of d[8] (f16), the 6-bit scales' high bits[8] (u16) and low bits
// [8] (u32), then nibble word w of row l at 64 + 32w + 4l, so every field is one block read. Sub-block j
// (32 values) is words 4j..4j+3 of a row: byte t holds value t in its low nibble and t + 16 in its high.
// pairs[byte] holds the two codebook values of a byte as FP16 (exact: they are integers below 128), so one
// 4-byte SLM gather decodes two weights.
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
void decode(global const uchar* block, local const half2* pairs, uint j, float2 e[16]) {
  const uint4 raw = intel_sub_group_block_read4((global const uint*)(block + 64 + j * 128));
  #pragma unroll
  for (uint w = 0; w < 4; ++w)
    #pragma unroll
    for (uint b = 0; b < 4; ++b) e[4 * w + b] = convert_float2(pairs[(raw[w] >> (8 * b)) & 255u]);
}

// One token's sum over the decoded sub-block, in moe_iq4xs's order: value t (low nibble) then t + 16.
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

#define TOKENS 4
__attribute__((intel_reqd_sub_group_size(8), reqd_work_group_size(128, 1, 1)))
kernel void moe_iq4xs_m(global const float* x, global const uchar* gate, global const uchar* up,
                        global const uint* routes, global float* act, uint k, uint n, uint used, uint m) {
  local half2 pairs[256];
  for (uint e = get_local_id(0); e < 256; e += 128) pairs[e] = convert_half2((float2)(codebook(e & 15u), codebook(e >> 4)));
  barrier(CLK_LOCAL_MEM_FENCE);
  const uint first = get_group_id(0) * 128 + get_sub_group_id() * 8, lane = get_sub_group_local_id();
  const uint slot = get_group_id(1), t = slot / used, own = slot % used;
  const uint expert = routes[t * 2 * used + own];
  // The group of the first token routing to the expert computes it for every token that does; in[c] is the
  // c-th such token's output row (token * used + its slot), all uniform.
  bool earlier = false;
  uint count = 1, in[TOKENS] = {slot, 0, 0, 0};
  global const float* xs_at[TOKENS] = {x + (size_t)t * k, x, x, x};
  for (uint u = 0; u < m; ++u)
    for (uint i = 0; i < used; ++i)
      if (u != t && routes[u * 2 * used + i] == expert) {
        if (u < t) earlier = true;
        else {
          in[count] = u * used + i;
          xs_at[count] = x + (size_t)u * k;
          ++count;
        }
      }
  if (first >= n || earlier) return;
  const uint blocks = k / 256;
  const size_t offset = ((size_t)expert * n + first) / 8 * blocks * 1088;
  global const uchar* g = gate + offset;
  global const uchar* u = up + offset;
  float gs[TOKENS] = {0.0f, 0.0f, 0.0f, 0.0f}, us[TOKENS] = {0.0f, 0.0f, 0.0f, 0.0f};
  #pragma nounroll
  for (uint b = 0; b < blocks; ++b, g += 1088, u += 1088) {
    const float gd = convert_float(as_half(intel_sub_group_block_read_us((global const ushort*)g)));
    const uint gh = intel_sub_group_block_read_us((global const ushort*)(g + 16));
    const uint gl = intel_sub_group_block_read((global const uint*)(g + 32));
    const float ud = convert_float(as_half(intel_sub_group_block_read_us((global const ushort*)u)));
    const uint uh = intel_sub_group_block_read_us((global const ushort*)(u + 16));
    const uint ul = intel_sub_group_block_read((global const uint*)(u + 32));
    #pragma nounroll
    for (uint j = 0; j < 8; ++j) {
      float2 ge[16], ue[16];
      decode(g, pairs, j, ge);
      decode(u, pairs, j, ue);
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

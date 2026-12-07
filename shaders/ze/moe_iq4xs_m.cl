// moe_iq4xs over m <= 2 tokens in one dispatch (the verify trunk): act[t][slot][r] = silu(gate_e[r] . x[t]) *
// (up_e[r] . x[t]) with e = routes[t][slot]. Grid (n / 128, m * used), 128 work-items; group y is token
// y / used's slot y % used. An expert both tokens route to is computed for both by token 0's group, from one
// read of its weights, and token 1's group for it leaves; about 3.5 of 8 experts are shared by consecutive
// tokens. Per token the arithmetic is moe_iq4xs's in its order, so every result is bit-identical to moe_iq4xs
// on that token alone. x: m rows of k; routes: m rows of 2 * used words (the expert ids, then the weights).
// One subgroup computes eight rows, lane = row; x is loaded once per subgroup (uniform).
// weights: experts matrices of n rows interleaved in groups of eight (qwen4_ze_interleave_iq4xs): per
// group and 256-value block, 1088 bytes of d[8] (f16), the 6-bit scales' high bits[8] (u16) and low bits
// [8] (u32), then nibble word w of row l at 64 + 32w + 4l, so every field is one block read. Sub-block j
// (32 values) is words 4j..4j+3 of a row: byte t holds value t in its low nibble and t + 16 in its high.
// pairs[byte] holds the two codebook values of a byte as FP16 (exact: they are integers below 128), so one
// 4-byte SLM gather decodes two weights for both tokens.
// SiLU as swiglu.cl lowers it: g * rcp(1 + exp2(-g * log2 e)).
#pragma OPENCL EXTENSION cl_intel_subgroups : enable
#pragma OPENCL EXTENSION cl_intel_subgroups_short : enable
#pragma OPENCL EXTENSION cl_khr_fp16 : enable

// The 16 codebook values as int8, four to a word.
float codebook(uint i) {
  const uint word = i < 4 ? 0xBFAD9881u : i < 8 ? 0xF6EADDCFu : i < 12 ? 0x26190D01u : 0x71594535u;
  return (float)(as_int(word << (24u - 8u * (i & 3u))) >> 24);
}

// Sub-block j of the lane's row in one group block against 32 values of x for token a and (with both) b.
float2 sub_block(global const uchar* block, local const half2* pairs, const float xa[32], const float xb[32], uint j,
                 bool both) {
  const uint4 raw = intel_sub_group_block_read4((global const uint*)(block + 64 + j * 128));
  float2 sum = 0.0f;
  #pragma unroll
  for (uint w = 0; w < 4; ++w) {
    #pragma unroll
    for (uint b = 0; b < 4; ++b) {
      const float2 e = convert_float2(pairs[(raw[w] >> (8 * b)) & 255u]);
      sum.x = fma(e.x, xa[4 * w + b], sum.x);
      sum.x = fma(e.y, xa[16 + 4 * w + b], sum.x);
      if (both) {
        sum.y = fma(e.x, xb[4 * w + b], sum.y);
        sum.y = fma(e.y, xb[16 + 4 * w + b], sum.y);
      }
    }
  }
  return sum;
}

// The 6-bit scale of sub-block j, less 32, from the high and low scale bits.
int scale_of(uint high, uint low, uint j) {
  return (int)(((low >> (4 * j)) & 15u) | (((high >> (2 * j)) & 3u) << 4)) - 32;
}

__attribute__((intel_reqd_sub_group_size(8), reqd_work_group_size(128, 1, 1)))
kernel void moe_iq4xs_m(global const float* x, global const uchar* gate, global const uchar* up,
                        global const uint* routes, global float* act, uint k, uint n, uint used, uint m) {
  local half2 pairs[256];
  for (uint e = get_local_id(0); e < 256; e += 128) pairs[e] = convert_half2((float2)(codebook(e & 15u), codebook(e >> 4)));
  barrier(CLK_LOCAL_MEM_FENCE);
  const uint first = get_group_id(0) * 128 + get_sub_group_id() * 8, lane = get_sub_group_local_id();
  const uint slot = get_group_id(1), t = slot / used, own = slot % used;
  const uint expert = routes[t * 2 * used + own];
  // The other token's slot with the same expert, if any.
  uint partner = used;
  if (m > 1)
    for (uint i = 0; i < used; ++i)
      if (routes[(1 - t) * 2 * used + i] == expert) partner = i;
  if (first >= n || (t == 1 && partner < used)) return;
  const bool both = t == 0 && partner < used;
  const uint blocks = k / 256;
  const size_t offset = ((size_t)expert * n + first) / 8 * blocks * 1088;
  global const uchar* g = gate + offset;
  global const uchar* u = up + offset;
  global const float* xa = x + (size_t)t * k;
  global const float* xb = x + (size_t)k;
  float2 gs = 0.0f, us = 0.0f;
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
      float as[32], bs[32];
      #pragma unroll
      for (uint i = 0; i < 8; ++i) {
        vstore4(vload4(0, xa + b * 256 + j * 32 + 4 * i), i, as);
        vstore4(both ? vload4(0, xb + b * 256 + j * 32 + 4 * i) : (float4)(0.0f), i, bs);
      }
      const float gstep = gd * (float)scale_of(gh, gl, j), ustep = ud * (float)scale_of(uh, ul, j);
      const float2 gp = sub_block(g, pairs, as, bs, j, both), up_ = sub_block(u, pairs, as, bs, j, both);
      gs.x = fma(gp.x, gstep, gs.x);
      us.x = fma(up_.x, ustep, us.x);
      if (both) {
        gs.y = fma(gp.y, gstep, gs.y);
        us.y = fma(up_.y, ustep, us.y);
      }
    }
  }
  const float ga = gs.x, ua = us.x;
  act[((size_t)t * used + own) * n + first + lane] = ga * native_recip(1.0f + native_exp2(-ga * 1.44269504f)) * ua;
  if (both) {
    const float gb = gs.y, ub = us.y;
    act[((size_t)used + partner) * n + first + lane] = gb * native_recip(1.0f + native_exp2(-gb * 1.44269504f)) * ub;
  }
}

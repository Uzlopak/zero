// The IQ4_XS gate and up projections of a Qwen4 mixture of experts for one token, joined by SiLU:
// act[slot][r] = silu(gate_e[r] . x) * (up_e[r] . x) with e = routes[slot]. Grid (used, ceil(n / 128)), 128
// work-items. Native SIMD8: one subgroup computes eight rows, lane = row, so x is loaded once (uniform)
// for its eight gate and eight up rows. n is a multiple of 32.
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

// Sub-block j of the lane's row in one group block, against its 32 values of x.
float sub_block(global const uchar* block, local const float2* pairs, const float x[32], uint j, uint h) {
  const uint4 raw = intel_sub_group_block_read4((global const uint*)(block + 256 + h * 192 + (j / 2) * 1024 + (j % 2) * 128));
  // The assembly instead reads the decoded pairs in this order directly.
  const uint4 delta = (raw ^ (raw >> 4)) & 0x00F000F0u;
  const uint4 alternating = raw ^ delta ^ (delta << 4);
  float sum = 0.0f;
  #pragma unroll
  for (uint w = 0; w < 4; ++w) {
    #pragma unroll
    for (uint b = 0; b < 4; ++b) {
      const float2 e = pairs[(alternating[w] >> (8 * b)) & 255u];
      sum = fma(e.x, x[4 * w + b], sum);
      sum = fma(e.y, x[16 + 4 * w + b], sum);
    }
  }
  return sum;
}

// The 6-bit scale of sub-block j, less 32, from the high and low scale bits.
int scale_of(uint high, uint low, uint j) {
  return (int)(((low >> (4 * j)) & 15u) | (((high >> (2 * j)) & 3u) << 4)) - 32;
}

__attribute__((intel_reqd_sub_group_size(8), reqd_work_group_size(128, 1, 1)))
kernel void moe_iq4xs(global const float* x, global const uchar* gate, global const uchar* up, global const uint* routes,
                      global float* act, uint k, uint n) {
  local float2 pairs[256];
  for (uint e = get_local_id(0); e < 256; e += 128) pairs[e] = (float2)(codebook(e & 15u), codebook(e >> 4));
  barrier(CLK_LOCAL_MEM_FENCE);
  // Rotate the six bits of the SIMD8 row index right by two. Each group visits
  // four 32-row strips spaced 128 rows apart. Smaller grids need consecutive rows.
  const uint group_row = get_group_id(1) * 16 + get_sub_group_id();
  const uint row = n == 512 ? (group_row >> 2) | ((group_row & 3) << 4) : group_row;
  const uint first = row * 8, lane = get_sub_group_local_id();
  if (first >= n) return;
  const uint blocks = k / 256, slot = get_group_id(0);
  const size_t group = ((size_t)routes[slot] * n + first) / 8;
  const size_t offset = (group / 4) * blocks * 4352 + (group % 4) * 64;
  global const uchar* g = gate + offset;
  global const uchar* u = up + offset;
  // x for sub-block j of block b: xj steps by 32 values per sub-block.
  global const float* xj = x;
  float gs = 0.0f, us = 0.0f;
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
    for (uint j = 0; j < 8; ++j, xj += 32) {
      float xs[32];
      #pragma unroll
      for (uint i = 0; i < 8; ++i) vstore4(vload4(0, xj + 4 * i), i, xs);
      gs = fma(sub_block(g, pairs, xs, j, group % 4), gd * (float)scale_of(gh, gl, j), gs);
      us = fma(sub_block(u, pairs, xs, j, group % 4), ud * (float)scale_of(uh, ul, j), us);
    }
  }
  act[(size_t)slot * n + first + lane] = gs * native_recip(1.0f + native_exp2(-gs * 1.44269504f)) * us;
}

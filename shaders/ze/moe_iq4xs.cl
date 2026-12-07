// The IQ4_XS gate and up projections of a Qwen4 mixture of experts for one token, joined by SiLU:
// act[slot][r] = silu(gate_e[r] . x) * (up_e[r] . x) with e = routes[slot]. Grid (n / 128, used), 128
// work-items. Native SIMD8: one subgroup computes eight rows, lane = row, so x is loaded once (uniform)
// for its eight gate and eight up rows. n is a multiple of 8.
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

// Sub-block j of the lane's row in one group block, against its 32 values of x.
float sub_block(global const uchar* block, local const half2* pairs, const float x[32], uint j) {
  const uint4 raw = intel_sub_group_block_read4((global const uint*)(block + 64 + j * 128));
  float sum = 0.0f;
  #pragma unroll
  for (uint w = 0; w < 4; ++w) {
    #pragma unroll
    for (uint b = 0; b < 4; ++b) {
      const float2 e = convert_float2(pairs[(raw[w] >> (8 * b)) & 255u]);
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
  local half2 pairs[256];
  for (uint e = get_local_id(0); e < 256; e += 128) pairs[e] = convert_half2((float2)(codebook(e & 15u), codebook(e >> 4)));
  barrier(CLK_LOCAL_MEM_FENCE);
  const uint first = get_group_id(0) * 128 + get_sub_group_id() * 8, lane = get_sub_group_local_id();
  if (first >= n) return;
  const uint blocks = k / 256, slot = get_group_id(1);
  const size_t offset = ((size_t)routes[slot] * n + first) / 8 * blocks * 1088;
  global const uchar* g = gate + offset;
  global const uchar* u = up + offset;
  float gs = 0.0f, us = 0.0f;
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
      float xs[32];
      #pragma unroll
      for (uint i = 0; i < 8; ++i) vstore4(vload4(0, x + b * 256 + j * 32 + 4 * i), i, xs);
      gs = fma(sub_block(g, pairs, xs, j), gd * (float)scale_of(gh, gl, j), gs);
      us = fma(sub_block(u, pairs, xs, j), ud * (float)scale_of(uh, ul, j), us);
    }
  }
  act[(size_t)slot * n + first + lane] = gs * native_recip(1.0f + native_exp2(-gs * 1.44269504f)) * us;
}

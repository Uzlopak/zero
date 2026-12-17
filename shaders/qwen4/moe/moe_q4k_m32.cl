// ze-options:
// moe_q4k over m = 32 tokens in one dispatch (the verify trunk): the Q4_K expert down projections,
// y[t][slot][r] = down_e[r] . x[t][slot] with e = routes[t][slot]. Grid (n / 128, m * used), 128 work-items;
// Group y is token y / used's slot y % used. One owner shares the weights across up to 16 matching tokens. Each group of
// 32 weights is decoded once, then each token's sum takes it in moe_q4k's order, so every result is
// bit-identical to moe_q4k on that token alone. x: m * used rows of k (row token * used + slot), stride apart;
// routes: m rows of 2 * used words (the expert ids, then the weights); y: m * used rows of n.
// weights: experts matrices of n rows interleaved in groups of eight rows (qwen4_ze_interleave_q4k): per group
// and 256-value block, 1152 bytes of d[8], dmin[8] (f16), the 12 scale bytes as three words per row, then the
// nibble words. One subgroup of 8 computes eight rows, lane = row, so every weight field is a block read and x is
// the same for every lane.
#pragma OPENCL EXTENSION cl_intel_subgroups : enable
#pragma OPENCL EXTENSION cl_intel_subgroups_short : enable
#pragma OPENCL EXTENSION cl_khr_fp16 : enable
#define TOKENS 16
__attribute__((intel_reqd_sub_group_size(8), reqd_work_group_size(128, 1, 1)))
kernel void moe_q4k_m32(global const float* x0, global const uchar* weights, global const uint* routes, global float* y) {
  const uint k=512, n=2048, stride=512, used=8, m=32;
  const uint first = get_group_id(0) * 128 + get_sub_group_id() * 8, lane = get_sub_group_local_id();
  if (first >= n) return;
  const uint slot = get_group_id(1), t = slot / used, own = slot % used;
  const uint expert = routes[t * 2 * used + own];
  // Top eight IDs are distinct within each token. Match at most one slot per token.
  uint mask = 0, slots[32];
  for (uint u = 0; u < m; ++u) {
    const uint match = sub_group_reduce_min(routes[u * 2 * used + lane] == expert ? lane : ~0u);
    slots[u] = u * used + match;
    if (match != ~0u) mask |= 1u << u;
  }
  // With more than 16 matches each half needs its own owner and accumulator bank.
  if (popcount(mask) > TOKENS) mask &= 0xffffu << (t & 16);
  if (ctz(mask) != t) return;
  const uint count = popcount(mask);
  uint in[TOKENS];
  for (uint c = 0; c < count; ++c, mask &= mask - 1) {
    in[c] = slots[ctz(mask)];
  }
  const uint blocks = k / 256;
  global const uchar* block = weights + (((size_t)expert * n + first) / 8) * blocks * 1152;
  float sum[TOKENS] = {0.0f, 0.0f, 0.0f, 0.0f};
  #pragma nounroll
  for (uint b = 0; b < blocks; ++b, block += 1152) {
    const float d = convert_float(as_half(intel_sub_group_block_read_us((global const ushort*)block)));
    const float dmin = convert_float(as_half(intel_sub_group_block_read_us((global const ushort*)(block + 16))));
    const uint word0 = intel_sub_group_block_read((global const uint*)(block + 32));
    const uint word1 = intel_sub_group_block_read((global const uint*)(block + 64));
    const uint word2 = intel_sub_group_block_read((global const uint*)(block + 96));
    #pragma nounroll
    for (uint pair = 0; pair < 4; ++pair) {
      uint nibbles[8];
      vstore8(intel_sub_group_block_read8((global const uint*)(block + 128 + pair * 256)), 0, nibbles);
      #pragma unroll
      for (uint odd = 0; odd < 2; ++odd) {
        // Scale j < 4 is byte j; later ones take two more bits from earlier bytes.
        const uint j = 2 * pair + odd;
        uint scale, minimum;
        if (j < 4) {
          scale = (word0 >> (8 * j)) & 63u;
          minimum = (word1 >> (8 * j)) & 63u;
        } else {
          const uint s = 8 * (j - 4), byte = (word2 >> s) & 255u;
          scale = (byte & 15u) | (((word0 >> s) >> 6 & 3u) << 4);
          minimum = (byte >> 4) | (((word1 >> s) >> 6 & 3u) << 4);
        }
        const float step = d * (float)scale, floor_ = dmin * (float)minimum;
        // The 32 weights of sub-block j, decoded once.
        float4 w4[8];
        #pragma unroll
        for (uint w = 0; w < 8; ++w) {
          // One mask takes the four nibbles of this sub-block; the bytes are then read as they are.
          const uchar4 q = as_uchar4((nibbles[w] >> (4 * odd)) & 0x0F0F0F0Fu);
          w4[w] = convert_float4(q) * step - floor_;
        }
        #pragma unroll
        for (uint c = 0; c < TOKENS; ++c) {
          if (c >= count) break;
          global const float* x = x0 + (size_t)in[c] * stride + b * 256 + j * 32;
          #pragma unroll
          for (uint w = 0; w < 8; ++w) sum[c] += dot(w4[w], vload4(w, x));
        }
      }
    }
  }
  #pragma unroll
  for (uint c = 0; c < TOKENS; ++c) {
    if (c >= count) break;
    y[(size_t)in[c] * n + first + lane] = sum[c];
  }
}

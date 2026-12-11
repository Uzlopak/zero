// moe_q4k_m8: moe_q4k_m for up to 8 tokens (the same expressions in the same order, so each token's result is bit-identical); the verify trunk uses it above 4 tokens.
// moe_q4k over m <= 8 tokens in one dispatch (the verify trunk): the Q4_K expert down projections,
// y[t][slot][r] = down_e[r] . x[t][slot] with e = routes[t][slot]. Grid (n / 128, m * used), 128 work-items;
// group y is token y / used's slot y % used. An expert several tokens route to is computed by the group of the
// first of them, for all of them, from one read of its weights; the others' groups for it leave. Each group of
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
#define TOKENS 8
__attribute__((intel_reqd_sub_group_size(8), reqd_work_group_size(128, 1, 1)))
kernel void moe_q4k_m8(global const float* x0, global const uchar* weights, global const uint* routes, global float* y,
                      uint k, uint n, uint stride, uint used, uint m) {
  const uint first = get_group_id(0) * 128 + get_sub_group_id() * 8, lane = get_sub_group_local_id();
  if (first >= n) return;
  const uint slot = get_group_id(1), t = slot / used, own = slot % used;
  const uint expert = routes[t * 2 * used + own];
  // The group of the first token routing to the expert computes it for every token that does; in[c] is the
  // c-th such token's row (token * used + its slot), all uniform. A token's experts are distinct (top-k), so
  // another token matches at most once: its route words are compared eight at a time, one per lane, and the
  // subgroup minimum is the matching slot. in[] is written by constant index, so it stays in registers.
  bool earlier = false;
  uint count = 1, in[TOKENS] = {slot, 0, 0, 0};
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
      if (c == count) in[c] = u * used + match;
    ++count;
  }
  if (earlier) return;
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

// The delta net's projection over m <= 8 tokens (the verify trunk with an f32 cache; one token for other head counts).
// Each block is decoded once into registers and multiplied
// into every token's sum with dense_q5k's own expressions in its order, so each token's result is
// bit-identical to a dense_q5k run on it alone. x: m rows of k. Rows below `split` go to y (m rows of split),
// the rest to z (m rows of n - split): the delta net's projection and its gate from one pass over the matrix.
// Layout, lanes and grid as dense_q5k: Q5_K is Q4_K with 32 bytes of fifth bits before the nibbles (bit s
// of byte i is value i of sub-block s); bytes 32g..32g+31 hold sub-block 2g in low nibbles and 2g+1 in high
// nibbles. A 176-byte block: d and dmin (half), 12 bytes of packed 6-bit scales and minimums, the fifth bits
// at 16, the nibbles at 48. One subgroup of 8 (the native width) per output row, sixteen rows per group of
// 128; lane l block-reads nibble words l + 8p and fifth-bit word l, so it holds values 4l..4l+3 of every
// sub-block and each sub-block's scale and minimum is uniform across the subgroup. Token 0's activations
// are loaded before the block is decoded; each later token's just before its sums (m is uniform).
// Eight rows share each 256-value block of 1408 bytes (qwen4_ze_interleave_q5k): row l of the group has its 16-byte header
// at 16 l, its fifth bits at 128 + 32 l and piece p of its nibbles at 384 + 256 p + 32 l.
#pragma OPENCL EXTENSION cl_intel_subgroups : enable
#define TOKENS 8
__attribute__((intel_reqd_sub_group_size(8), reqd_work_group_size(128, 1, 1)))
kernel void dense_q5k_gdn_verify(global const float* x, global const uchar* weights, global float* y, global float* z, uint k,
                        uint n, uint split, uint m) {
  const uint row = get_group_id(0) * 16 + get_sub_group_id(), lane = get_sub_group_local_id();
  if (row >= n) return;
  const uint blocks = k / 256;
  // In MTP EH, all streams share the embedding half of the input.
  const uint shared_blocks = (m >> 31) ? blocks / 2 : 0;
  m &= 0x7fffffffu;
  global const uchar* block = weights + (size_t)(row / 8) * blocks * 1408;
  const uint lane_row = row % 8;  // the row's place in its group of eight
  float sum[TOKENS] = {0.0f, 0.0f, 0.0f, 0.0f};
  #pragma nounroll
  for (uint b = 0; b < blocks; ++b, block += 1408) {
    float4 xs[8];
    #pragma unroll
    for (uint j = 0; j < 8; ++j) xs[j] = vload4(0, x + b * 256 + j * 32 + 4 * lane);
    const half2 dm = as_half2(*(global const uint*)(block + 16 * lane_row));
    const float d = convert_float(dm.x), dmin = convert_float(dm.y);
    const uint3 packed = vload3(0, (global const uint*)(block + 16 * lane_row + 4));
    const uint4 words = (uint4)(intel_sub_group_block_read((global const uint*)(block + 384 + 32 * lane_row)),
                                intel_sub_group_block_read((global const uint*)(block + 640 + 32 * lane_row)),
                                intel_sub_group_block_read((global const uint*)(block + 896 + 32 * lane_row)),
                                intel_sub_group_block_read((global const uint*)(block + 1152 + 32 * lane_row)));
    const uint fifth = intel_sub_group_block_read((global const uint*)(block + 128 + 32 * lane_row));
    const uint4 f = (uint4)(fifth, fifth >> 8, fifth >> 16, fifth >> 24);
    float4 values[8];
    #pragma unroll
    for (uint p = 0; p < 4; ++p) {
      const uint bits = words[p];
      const uchar4 low = as_uchar4(bits & 0x0F0F0F0Fu), high = as_uchar4((bits >> 4) & 0x0F0F0F0Fu);
      #pragma unroll
      for (uint odd = 0; odd < 2; ++odd) {
        const uint j = 2 * p + odd;
        uint scale, minimum;
        if (j < 4) {
          scale = (packed.x >> (8 * j)) & 63u;
          minimum = (packed.y >> (8 * j)) & 63u;
        } else {
          const uint s = 8 * (j - 4), byte = (packed.z >> s) & 255u;
          scale = (byte & 15u) | (((packed.x >> s) >> 6 & 3u) << 4);
          minimum = (byte >> 4) | (((packed.y >> s) >> 6 & 3u) << 4);
        }
        uint4 q = convert_uint4(odd ? high : low);
        q |= ((f >> j) & 1u) << 4;
        values[j] = convert_float4(q) * (d * (float)scale) - dmin * (float)minimum;
        sum[0] += dot(values[j], xs[j]);
      }
    }
    #pragma unroll
    for (uint t = 1; t < TOKENS; ++t) {
      if (t >= m) break;
      if (b < shared_blocks) { sum[t] = sum[0]; continue; }
      #pragma unroll
      for (uint j = 0; j < 8; ++j) xs[j] = vload4(0, x + (size_t)t * k + b * 256 + j * 32 + 4 * lane);
      #pragma unroll
      for (uint j = 0; j < 8; ++j) sum[t] += dot(values[j], xs[j]);
    }
  }
  global float* out = row < split ? y + row : z + (row - split);
  const uint stride = row < split ? split : n - split;
  #pragma unroll
  for (uint t = 0; t < TOKENS; ++t) {
    if (t >= m) break;
    const float total = sub_group_reduce_add(sum[t]);
    if (lane == 0) out[(size_t)t * stride] = total;
  }
}

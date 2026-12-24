// ze-options:
// Single-token GDN input projections for width 2048, 16 key heads and 32 value heads.
// Eight SIMD8 subgroups per workgroup. Each computes one row of one projection.
// The first 64 rows are Q8_0 beta and alpha. Split dense_proj_q8's logical 16 lanes into
// two eight-lane halves. Each lane keeps its original panel sequence and FP32 order.
// The rates' weights and scales are as pack_q8_tiles gives them: rows in tiles of eight, 128-byte weight pieces and 16-byte scale pieces by turns.
#pragma OPENCL EXTENSION cl_intel_subgroups : enable
static float rates_dot(global const float* x, global const uint* words, global const uint* scales,
                       uint row, uint lane) {
  float sum[2] = {0.0f, 0.0f};
  for (uint b = 0; b < 8; ++b) {
    #pragma unroll
    for (uint half_id = 0; half_id < 2; ++half_id) {
      const uint panel = b * 16 + half_id * 8 + lane, tile = row / 8 * 8 * 128;
      const float scale = vload_half(tile / 2 + b * 64 + row % 8 * 8 + half_id * 4 + lane / 2, (global const half*)scales);
      const char16 q = as_char16(vload4(tile + panel / 8 * 64 + row % 8 * 8 + lane, words));
      const float16 a = vload16(panel, x);
      // Word 1 starts the chain, followed by words 0, 2 and 3. Each runs high byte first.
      float product = convert_float(q[7]) * a[7];
      #pragma unroll
      for (uint i = 1; i < 16; ++i) {
        const uint j = i < 8 ? 7 - i : (i ^ 3);
        product = fma(convert_float(q[j]), a[j], product);
      }
      sum[half_id] = fma(product, scale, sum[half_id]);
    }
  }
  for (uint distance = 1; distance < 8; distance *= 2) {
    sum[0] += intel_sub_group_shuffle(sum[0], lane ^ distance);
    sum[1] += intel_sub_group_shuffle(sum[1], lane ^ distance);
  }
  return sum[0] + sum[1];
}

// Q5_K: as Q4_K with 32 bytes of fifth bits before the nibbles: bit s of byte i is value i of sub-block s.
// Bytes 32g..32g+31 hold sub-block 2g in low nibbles and 2g+1 in high nibbles. A 176-byte block: d and dmin
// (half), 12 bytes of packed 6-bit scales and minimums, the fifth bits at 16, the nibbles at 48.
// One subgroup of 8, the Arc 140T's native width, computes one output row; eight rows per workgroup of 64.
// Lane l block-reads nibble words l, l + 8, l + 16, l + 24 and fifth-bit word l: each read is one contiguous
// 32-byte row across the eight lanes. Lane l so holds values 4l..4l+3 of every sub-block, and each sub-block's
// scale and minimum is uniform across the subgroup.
// Eight rows share each 256-value block of 1408 bytes (qwen4_ze_interleave_q5k): row l of the group has its 16-byte header
// at 16 l, its fifth bits at 128 + 32 l and piece p of its nibbles at 384 + 256 p + 32 l.
// Weights contain 12288 rows of eight consecutive Q5_K blocks.
__attribute__((intel_reqd_sub_group_size(8), reqd_work_group_size(64, 1, 1)))
kernel void dense_q5k_gdn(global const float* x, global const uchar* weights, global float* y,
                          global const uint* words, global const uint* scales, global float* rates) {
  const uint index = get_group_id(0) * 8 + get_sub_group_id(), lane = get_sub_group_local_id();
  if (index < 64) {
    const float rate = rates_dot(x, words, scales, index, lane);
    if (lane == 0) rates[index] = rate;
    return;
  }
  const uint row = index - 64, blocks = 8;
  global const uchar* block = weights + (size_t)(row / 8) * blocks * 1408;
  const uint lane_row = row % 8;  // the row's place in its group of eight
  float sum = 0.0f;
  #pragma unroll 2
  for (uint b = 0; b < blocks; ++b, block += 1408) {
    // Activations 4 * lane .. 4 * lane + 3 of each of the block's eight 32-value sub-blocks.
    float4 xs[8];
    #pragma unroll
    for (uint j = 0; j < 8; ++j) xs[j] = vload4(0, x + b * 256 + j * 32 + 4 * lane);
    const half2 dm = as_half2(*(global const uint*)(block + 16 * lane_row));
    const float d = convert_float(dm.x), dmin = convert_float(dm.y);
    const uint3 packed = vload3(0, (global const uint*)(block + 16 * lane_row + 4));
    // Nibble word 8p + lane: bytes 4 * lane .. 4 * lane + 3 of the 32 holding sub-blocks 2p (low nibbles) and
    // 2p + 1 (high nibbles). Fifth-bit word lane: the same four values, bit j for sub-block j.
    const uint4 nibbles = (uint4)(intel_sub_group_block_read((global const uint*)(block + 384 + 32 * lane_row)),
                                intel_sub_group_block_read((global const uint*)(block + 640 + 32 * lane_row)),
                                intel_sub_group_block_read((global const uint*)(block + 896 + 32 * lane_row)),
                                intel_sub_group_block_read((global const uint*)(block + 1152 + 32 * lane_row)));
    const uint fifth = intel_sub_group_block_read((global const uint*)(block + 128 + 32 * lane_row));
    const uint4 f = (uint4)(fifth, fifth >> 8, fifth >> 16, fifth >> 24);
    #pragma unroll
    for (uint p = 0; p < 4; ++p) {
      const uint bits = nibbles[p];
      const uint4 bytes = (uint4)(bits, bits >> 8, bits >> 16, bits >> 24);
      #pragma unroll
      for (uint odd = 0; odd < 2; ++odd) {
        // Sub-block j's 6-bit scale and minimum, the same for every lane: j < 4 is byte j; later ones take
        // two more bits from earlier bytes.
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
        uint4 q = (odd ? bytes >> 4 : bytes) & 15u;
        q |= ((f >> j) & 1u) << 4;
        const float4 values = convert_float4(q) * (d * (float)scale) - dmin * (float)minimum;
        sum += dot(values, xs[j]);
      }
    }
  }
  const float total = sub_group_reduce_add(sum);
  if (lane == 0) y[row] = total;
}

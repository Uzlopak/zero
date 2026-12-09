// Q5_K expert products of one token, for the MTP block: y[slot * n + row] = dot(row of expert routes[slot], x +
// slot * xstride). xstride 0 gives every slot the same input (gate and up), the expert width the slot's own
// (down). Grid ((n + 15) / 16, used); otherwise as dense_q5k. routes: `used` expert indices then their weights
// (moe_top).
// Q5_K: as Q4_K with 32 bytes of fifth bits before the nibbles: bit s of byte i is value i of sub-block s.
// Bytes 32g..32g+31 hold sub-block 2g in low nibbles and 2g+1 in high nibbles. A 176-byte block: d and dmin
// (half), 12 bytes of packed 6-bit scales and minimums, the fifth bits at 16, the nibbles at 48.
// One subgroup of 8, the Arc 140T's native width, computes one output row; sixteen rows per workgroup of 128.
// Lane l block-reads nibble words l, l + 8, l + 16, l + 24 and fifth-bit word l: each read is one contiguous
// 32-byte row across the eight lanes. Lane l so holds values 4l..4l+3 of every sub-block, and each sub-block's
// scale and minimum is uniform across the subgroup.
#pragma OPENCL EXTENSION cl_intel_subgroups : enable
__attribute__((intel_reqd_sub_group_size(8), reqd_work_group_size(128, 1, 1)))
kernel void moe_q5k(global const float* x0, global const uchar* weights, global const uint* routes, global float* y,
                    uint k, uint n, uint xstride) {
  const uint row = get_group_id(0) * 16 + get_sub_group_id(), lane = get_sub_group_local_id(), slot = get_group_id(1);
  if (row >= n) return;
  const uint blocks = k / 256;
  global const float* x = x0 + (size_t)slot * xstride;
  global const uchar* block = weights + ((size_t)routes[slot] * n + row) * blocks * 176;
  // This lane's activations in block b: xb + j * 32 for sub-block j; xb steps by a block.
  global const float* xb = x + 4 * lane;
  float sum = 0.0f;
  #pragma nounroll
  for (uint b = 0; b < blocks; ++b, block += 176, xb += 256) {
    // Activations 4 * lane .. 4 * lane + 3 of each of the block's eight 32-value sub-blocks.
    float4 xs[8];
    #pragma unroll
    for (uint j = 0; j < 8; ++j) xs[j] = vload4(0, xb + j * 32);
    const half2 dm = as_half2(*(global const uint*)block);
    const float d = convert_float(dm.x), dmin = convert_float(dm.y);
    const uint3 packed = vload3(0, (global const uint*)(block + 4));
    // Nibble word 8p + lane: bytes 4 * lane .. 4 * lane + 3 of the 32 holding sub-blocks 2p (low nibbles) and
    // 2p + 1 (high nibbles). Fifth-bit word lane: the same four values, bit j for sub-block j.
    const uint4 words = intel_sub_group_block_read4((global const uint*)(block + 48));
    const uint fifth = intel_sub_group_block_read((global const uint*)(block + 16));
    const uint4 f = (uint4)(fifth, fifth >> 8, fifth >> 16, fifth >> 24);
    #pragma unroll
    for (uint p = 0; p < 4; ++p) {
      const uint bits = words[p];
      // One mask per nibble half; the bytes are then read as they are.
      const uchar4 low = as_uchar4(bits & 0x0F0F0F0Fu), high = as_uchar4((bits >> 4) & 0x0F0F0F0Fu);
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
        uint4 q = convert_uint4(odd ? high : low);
        q |= ((f >> j) & 1u) << 4;
        const float4 values = convert_float4(q) * (d * (float)scale) - dmin * (float)minimum;
        sum += dot(values, xs[j]);
      }
    }
  }
  const float total = sub_group_reduce_add(sum);
  if (lane == 0) y[(size_t)slot * n + row] = total;
}

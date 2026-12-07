// Q5_K: as Q4_K with 32 bytes of fifth bits before the nibbles: bit s of byte i is value i of sub-block s.
// Bytes 32g..32g+31 hold sub-block 2g in low nibbles and 2g+1 in high nibbles.
// One subgroup of 16 computes one output row; eight rows per workgroup of 128.
// A block holds 256 weights. Each lane block-reads two of its 32 weight words
// (words lane and lane + 16, four bytes each) and loads the matching activations.
// weights: n rows of k/256 blocks. See src/qwen4_ze_dense.hpp.
#pragma OPENCL EXTENSION cl_intel_subgroups : enable
#define KERNEL(name) __attribute__((intel_reqd_sub_group_size(16), reqd_work_group_size(128, 1, 1))) \
kernel void name(global const float* x, global const uchar* weights, global float* y, uint k, uint n)
#define PROLOGUE(bytes) \
  const uint row = get_group_id(0) * 8 + get_sub_group_id(), lane = get_sub_group_local_id(); \
  if (row >= n) return; \
  const uint blocks = k / 256; \
  global const uchar* block = weights + (size_t)row * blocks * bytes; \
  float sum = 0.0f;
#define EPILOGUE \
  const float total = sub_group_reduce_add(sum); \
  if (lane == 0) y[row] = total;
#define HALF(p) vload_half(0, (global const half*)(p))

KERNEL(dense_q5k) {
  PROLOGUE(176)
  #pragma nounroll
  for (uint b = 0; b < blocks; ++b, block += 176) {
    const float d = HALF(block), dmin = HALF(block + 2);
    const uint3 packed = vload3(0, (global const uint*)(block + 4));
    const uint2 words = intel_sub_group_block_read2((global const uint*)(block + 48));
    // Lanes 0-7 hold the 32 bytes of fifth bits.
    const uint fifths = intel_sub_group_block_read((global const uint*)(block + 16));
    const uint fifth = intel_sub_group_shuffle(fifths, lane & 7);
    #pragma unroll
    for (uint half_ = 0; half_ < 2; ++half_) {
      const uint w = lane + 16 * half_, bits = half_ ? words.y : words.x;
      const uint g = w / 8, at = 4 * (w % 8);
      const uint4 bytes = (uint4)(bits, bits >> 8, bits >> 16, bits >> 24);
      #pragma unroll
      for (uint odd = 0; odd < 2; ++odd) {
        // Scale j < 4 is byte j; later ones take two more bits from earlier bytes.
        const uint j = 2 * g + odd, word1 = packed.y, word2 = packed.z;
        uint scale, minimum;
        if (j < 4) {
          scale = (packed.x >> (8 * j)) & 63u;
          minimum = (word1 >> (8 * j)) & 63u;
        } else {
          const uint s = 8 * (j - 4), byte = (word2 >> s) & 255u;
          scale = (byte & 15u) | (((packed.x >> s) >> 6 & 3u) << 4);
          minimum = (byte >> 4) | (((word1 >> s) >> 6 & 3u) << 4);
        }
        uint4 q = (odd ? bytes >> 4 : bytes) & 15u;
        q |= (((uint4)(fifth, fifth >> 8, fifth >> 16, fifth >> 24) >> j) & 1u) << 4;
        const float4 values = convert_float4(q) * (d * (float)scale) - dmin * (float)minimum;
        sum += dot(values, vload4(0, x + b * 256 + j * 32 + at));
      }
    }
  }
  EPILOGUE
}

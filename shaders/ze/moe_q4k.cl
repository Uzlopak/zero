// The Q4_K expert down projections of one token over the routed experts. Group y is the route slot:
// its expert is routes[slot], its input x + slot * stride, its output y + slot * n.
// weights: experts matrices of n rows, interleaved in groups of eight rows (qwen4_ze_interleave_q4k).
// One subgroup of 8 computes eight rows, lane = row, so x is loaded once for them and every weight
// field is a block read; 128 rows per workgroup of 128. n is a multiple of 8.
// See src/qwen4_ze_moe.hpp.
#pragma OPENCL EXTENSION cl_intel_subgroups : enable
#pragma OPENCL EXTENSION cl_intel_subgroups_short : enable
#pragma OPENCL EXTENSION cl_khr_fp16 : enable
__attribute__((intel_reqd_sub_group_size(8), reqd_work_group_size(128, 1, 1)))
kernel void moe_q4k(global const float* x0, global const uchar* weights, global const uint* routes, global float* y,
                    uint k, uint n, uint stride) {
  const uint first = get_group_id(0) * 128 + get_sub_group_id() * 8, lane = get_sub_group_local_id();
  if (first >= n) return;
  const uint blocks = k / 256, slot = get_group_id(1);
  global const float* x = x0 + (size_t)slot * stride;
  global const uchar* block = weights + (((size_t)routes[slot] * n + first) / 8) * blocks * 1152;
  float sum = 0.0f;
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
        #pragma unroll
        for (uint w = 0; w < 8; ++w) {
          const uint word = nibbles[w] >> (4 * odd);
          const uint4 q = (uint4)(word, word >> 8, word >> 16, word >> 24) & 15u;
          sum += dot(convert_float4(q) * step - floor_, vload4(0, x + b * 256 + j * 32 + w * 4));
        }
      }
    }
  }
  y[(size_t)slot * n + first + lane] = sum;
}

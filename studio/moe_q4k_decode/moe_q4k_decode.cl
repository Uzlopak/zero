// ze-options:
// Single-token Q4_K expert down and weighted sum. Launch 64 groups of 256 threads.
#pragma OPENCL EXTENSION cl_intel_subgroups : enable
#pragma OPENCL EXTENSION cl_khr_fp16 : enable
__attribute__((intel_reqd_sub_group_size(8), reqd_work_group_size(256, 1, 1)))
kernel void moe_q4k_decode(global const float* x0, global const uint* words, global const uint* ids,
                           global float* outputs, global const float* shared, global const float* gate,
                           global const uint* routes, global float* y) {
  const uint slot = get_sub_group_id() / 4, strip = get_sub_group_id() % 4;
  const uint first = get_group_id(0) * 32 + strip * 8, lane = get_sub_group_local_id();
  global const float* x = x0 + slot * 512;
  const uint blocks = 2;
  global const uchar* block = (global const uchar*)words + (ids[slot] * 256 + first / 8) * 2304;
  float sum = 0.0f;
  #pragma nounroll
  for (uint b = 0; b < blocks; ++b, block += 1152) {
    // One block read for the 128-byte header: lane i gets dword i (d pairs for i < 4, dmin pairs above) and
    // word0..word2 of row i. Row lane takes d and dmin from dwords lane / 2 and 4 + lane / 2, its half by lane parity.
    const uint4 head = intel_sub_group_block_read4((global const uint*)block);
    const uint half_shift = 16 * (lane & 1);
    const float d = convert_float(as_half((ushort)(intel_sub_group_shuffle(head.x, lane / 2) >> half_shift)));
    const float dmin = convert_float(as_half((ushort)(intel_sub_group_shuffle(head.x, 4 + lane / 2) >> half_shift)));
    const uint word0 = head.y, word1 = head.z, word2 = head.w;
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
          // One mask takes the four nibbles; the bytes are then read as they are.
          const uint4 q = convert_uint4(as_uchar4(word & 0x0F0F0F0Fu));
          sum += dot(convert_float4(q) * step - floor_, vload4(0, x + b * 256 + j * 32 + w * 4));
        }
      }
    }
  }
  const uint row = first + lane;
  outputs[slot * 2048 + row] = sum;
  // SIMD8 lanes occupy consecutive words of each slot. Eight slots form a 64-word strip.
  local float partial[4][8][8];
  partial[strip][slot][lane] = sum;
  barrier(CLK_LOCAL_MEM_FENCE);
  if (slot == 0) {
    float combined = shared[row] / (1.0f + exp(-gate[0]));
    global const float* weights = (global const float*)(routes + 8);
    for (uint s = 0; s < 8; ++s) combined = fma(partial[strip][s][lane], weights[s], combined);
    y[row] = combined;
  }
}

// Q6_K padded to 212 bytes: 128 low-nibble bytes, 64 bytes of top bit pairs, 16
// int8 scales (one per 16 values), d. In each half of 128 values, part p (32
// values) takes nibble p/2 of low bytes 32(p%2).., and bits 2p of the top bytes.
// One subgroup of 16 computes one output row; eight rows per workgroup of 128.
// A block holds 256 weights. Each lane block-reads two of its 32 weight words
// (words lane and lane + 16, four bytes each) and loads the matching activations.
// weights: n rows of k/256 blocks. See src/qwen4_ze_dense.hpp.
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

KERNEL(dense_q6k) {
  PROLOGUE(212)
  #pragma nounroll
  for (uint b = 0; b < blocks; ++b, block += 212) {
    const float d = HALF(block + 208);
    const uint2 words = intel_sub_group_block_read2((global const uint*)block);
    #pragma unroll
    for (uint half_ = 0; half_ < 2; ++half_) {
      // Words 0-15 of the low bytes are values 0-127, words 16-31 values 128-255.
      const uint w = lane, bits = half_ ? words.y : words.x;
      const uint part = w / 8, at = 4 * (w % 8);
      const uint top = *(global const uint*)(block + 128 + half_ * 32 + at);
      const uint4 low = (uint4)(bits, bits >> 8, bits >> 16, bits >> 24);
      const uint4 pairs = (uint4)(top, top >> 8, top >> 16, top >> 24);
      #pragma unroll
      for (uint upper = 0; upper < 2; ++upper) {
        const uint p = part + 2 * upper;
        const uint4 q = ((upper ? low >> 4 : low) & 15u) | (((pairs >> (2 * p)) & 3u) << 4);
        const float scale = d * (float)*(global const char*)(block + 192 + half_ * 8 + p * 2 + at / 16);
        const float4 a = vload4(0, x + b * 256 + half_ * 128 + p * 32 + at);
        sum = fma(dot(convert_float4(convert_int4(q) - 32), a), scale, sum);
      }
    }
  }
  EPILOGUE
}

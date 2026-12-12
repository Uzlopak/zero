// IQ4_XS: d, 16 high scale bits, 4 low scale bytes, 128 index bytes. Sub-block j
// (32 values) is bytes 16j..16j+15: low nibbles are values 0-15, high 16-31.
// One subgroup of 16 computes one output row; eight rows per workgroup of 128.
// A block holds 256 weights. Each lane block-reads two of its 32 weight words
// (words lane and lane + 16, four bytes each) and loads the matching activations.
// weights: n rows of k/256 blocks. See src/qwen4/layers/qwen4_ze_dense.hpp.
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

// The 16 codebook values as int8, four to a word: a lookup is two selects and a
// shift, which is much faster than reading a table from memory.
float4 codebook4(uint4 i) {
  const uint4 word = select(select((uint4)0xBFAD9881u, (uint4)0xF6EADDCFu, i > 3u),
                            select((uint4)0x26190D01u, (uint4)0x71594535u, i > 11u), i > 7u);
  return convert_float4(as_int4(word << (24u - 8u * (i & 3u))) >> 24);
}
KERNEL(dense_iq4xs) {
  PROLOGUE(136)
  #pragma nounroll
  for (uint b = 0; b < blocks; ++b, block += 136) {
    const float d = HALF(block);
    const uint high = *(global const ushort*)(block + 2), low = *(global const uint*)(block + 4);
    const uint2 words = intel_sub_group_block_read2((global const uint*)(block + 8));
    #pragma unroll
    for (uint half_ = 0; half_ < 2; ++half_) {
      const uint w = lane + 16 * half_, bits = half_ ? words.y : words.x;
      const uint j = w / 4, at = 4 * (w % 4);
      const uint scale = ((low >> (4 * j)) & 15u) | (((high >> (2 * j)) & 3u) << 4);
      const float step = d * (float)((int)scale - 32);
      const float4 first = vload4(0, x + b * 256 + j * 32 + at), second = vload4(0, x + b * 256 + j * 32 + 16 + at);
      const uint4 bytes = (uint4)(bits, bits >> 8, bits >> 16, bits >> 24);
      const uint4 a = bytes & 15u, c = (bytes >> 4) & 15u;
      const float4 u = codebook4(a), v = codebook4(c);
      sum = fma(dot(u, first) + dot(v, second), step, sum);
    }
  }
  EPILOGUE
}

// ze-options: -cl-intel-greater-than-4GB-buffer-required -cl-intel-256-GRF-per-thread
// Numerical baseline for the 64-token OpenCL tile. The handwritten SIMD8
// kernel covers 64 tokens x 256 rows with private weights and two activation buffers.
// A batch's Q5_K projection on the matrix engine with tiled FP16 activations (f16_pack_tiled)
// and their FP16 rounding errors (low), multiplied by the same weights in the same
// pass. y[token * n + row]; n a multiple of 128, k of 256. The 5-bit q is exact in FP16; a value is
// q * (d * scale) - dmin * min per 32, so the activations' sum per 32 (their product with ones) gives
// the minimum's share.
// Work-group of 16 subgroups of 8 = 64 tokens x 128 rows, k in steps of 32 (one sub-block). Each step
// every subgroup decodes one row tile (lane = row) into ready B operands, and each copies one
// token tile's values or errors into SLM; then every subgroup multiplies 4 token tiles by 2 row tiles
// from SLM. SLM is one 17.5 KB buffer: a barrier after the stores
// orders them before the reads, and a barrier at the end of the step orders its reads before the next
// step rewrites the buffer.
// Grid (m / 64, n / 128).
// A block of 256 values is 176 bytes: f16 d and dmin, 12 bytes of 6-bit scales and mins, 32 bytes
// of fifth bits (bit s of byte i is value i of sub-block s), then 32 words of nibbles; sub-blocks
// 2p and 2p+1 are the low and high nibbles of words 8p..8p+7.
// Eight rows share each 256-value block of 1408 bytes (qwen4_ze_interleave_q5k): row l of the group has its 16-byte header
// at 16 l, its fifth bits at 128 + 32 l and piece p of its nibbles at 384 + 256 p + 32 l.
#pragma OPENCL EXTENSION cl_intel_subgroup_matrix_multiply_accumulate : enable
#pragma OPENCL EXTENSION cl_khr_fp16 : enable
#pragma OPENCL EXTENSION cl_intel_subgroups : enable
#pragma OPENCL EXTENSION cl_intel_subgroup_local_block_io : enable
#define TS 4  // token tiles per subgroup
#define RS 2  // row tiles per subgroup

// SLM of one step. b: per row tile, the low and high B operands (dword i * 8 + l = k-pair i of row l).
// a: per token tile, values low/high and errors low/high (dword i * 8 + l = k-pair l of token i).
// coef: d * scale and -dmin * min per row.
typedef struct {
  uint b[16][2][64];
  uint a[8][4][64];
  float coef[2][128];
  float sums[2][64];  // per token: its values' and its errors' sum
} Step;

__attribute__((intel_reqd_sub_group_size(8), reqd_work_group_size(128, 1, 1)))
kernel void dense_q5k_prefill(global const uint* restrict words, global const uint* restrict low, global const uchar* restrict weights,
                          global float* restrict y, uint m, uint k, uint n) {
  local Step slm;
  const uint sg = get_sub_group_id(), lane = get_sub_group_local_id();
  const uint token0 = get_group_id(0) * 64, row0 = get_group_id(1) * 128, blocks = k / 256;
  if (blocks == 0) return;
  // 0x3C00 is 1.0 in FP16: the product with ones sums the activations.
  const int8 ones = as_int8((uint8)(0x3C003C00u));
  // Copy role: token tile sg % 8, values (sg < 8) or errors; its tile pointer is uniform.
  const uint ct = sg % 8, ca = sg / 8;
  // Extra copy roles in a short workgroup reuse the last valid tile; their outputs are masked below.
  global const uint* src = (ca ? low : words) + (size_t)min(token0 / 8 + ct, (m - 1) / 8) * (k * 4);
  // Decode role: row tile sg, lane = row.
  global const uchar* wrow = weights + (size_t)(row0 / 8 + sg) * blocks * 1408;
  // Compute role: token tiles tb .. tb + 3, row tiles rb, rb + 1.
  const uint tb = (sg % 2) * TS, rb = (sg / 2) * RS;
  float8 acc[TS][RS];
  #pragma unroll
  for (uint t = 0; t < TS; ++t)
    #pragma unroll
    for (uint c = 0; c < RS; ++c) acc[t][c] = (float8)(0.0f);

  #pragma nounroll
  for (uint s = 0; s < blocks * 8; ++s) {
    // Step s is sub-block j of its block.
    const uint j = s % 8;
    local Step* to = &slm;
    global const uchar* block = wrow + (size_t)(s / 8) * 1408;
    const uint4 header = vload4(0, (global const uint*)(block + 16 * lane));
    const float d = convert_float(as_half2(header.x).x), dmin = convert_float(as_half2(header.x).y);
    // Scale and minimum of sub-block j: 6 bits of byte j of the first two words (j < 4), or a nibble of
    // byte j - 4 of the third word and the top two bits of the first two words' byte j - 4.
    uint step, minimum;
    if (j < 4) {
      step = (header.y >> (8 * j)) & 63u;
      minimum = (header.z >> (8 * j)) & 63u;
    } else {
      const uint sh = 8 * (j - 4), byte = (header.w >> sh) & 255u;
      step = (byte & 15u) | (((header.y >> sh) >> 6 & 3u) << 4);
      minimum = (byte >> 4) | (((header.z >> sh) >> 6 & 3u) << 4);
    }
    to->coef[0][sg * 8 + lane] = d * (float)step;
    to->coef[1][sg * 8 + lane] = -dmin * (float)minimum;
    // The 5-bit values as FP16 pairs: the low or high nibble of the word plus the fifth bit.
    const uint8 nibbles = vload8(0, (global const uint*)(block + 384 + 256 * (j / 2) + 32 * lane));
    const uint8 fifth_bits = vload8(0, (global const uint*)(block + 128 + 32 * lane));
    const uint8 q = ((nibbles >> (4 * (j & 1))) & 0x0F0F0F0Fu) | (((fifth_bits >> j) & 0x01010101u) << 4);
    uint right[16];
    #pragma unroll
    for (uint w = 0; w < 8; ++w)
      vstore2(as_uint2(convert_half4(as_uchar4(((const uint*)&q)[w]))), w, right);
    // A channel's FP16 word index is channel/2; channel&1 selects its half.
    intel_sub_group_block_write8(to->b[sg][0], vload8(0, right));
    intel_sub_group_block_write8(to->b[sg][1], vload8(1, right));
    {
      // Each 16-channel half holds eight consecutive words per token, with the eight tokens together.
      uint lo[8], hi[8];
      // Logical subgroup 8 is native SIMD8: lane l reads word l of each token (stride 8 words).
      // The SLM block stores retain that mapping: adjacent lanes occupy consecutive words across banks.
      vstore8(intel_sub_group_block_read8(src + s * 128), 0, lo);
      vstore8(intel_sub_group_block_read8(src + s * 128 + 64), 0, hi);
      intel_sub_group_block_write8(to->a[ct][2 * ca], vload8(0, lo));
      intel_sub_group_block_write8(to->a[ct][2 * ca + 1], vload8(0, hi));
      // Each copy subgroup sums its own half (values or errors); element i of every lane is token i's sum.
      const uint8 l8 = vload8(0, lo), h8 = vload8(0, hi);
      float8 sum = intel_sub_group_f16_f16_matrix_mad_k16(as_int8(l8), ones, (float8)(0.0f));
      sum = intel_sub_group_f16_f16_matrix_mad_k16(as_int8(h8), ones, sum);
      float mine = sum.s0;
      mine = lane == 1 ? sum.s1 : mine;
      mine = lane == 2 ? sum.s2 : mine;
      mine = lane == 3 ? sum.s3 : mine;
      mine = lane == 4 ? sum.s4 : mine;
      mine = lane == 5 ? sum.s5 : mine;
      mine = lane == 6 ? sum.s6 : mine;
      mine = lane == 7 ? sum.s7 : mine;
      to->sums[ca][ct * 8 + lane] = mine;
    }
    barrier(CLK_LOCAL_MEM_FENCE);

    local const Step* from = to;
    #pragma unroll
    for (uint t = 0; t < TS; ++t) {
      const uint tt = tb + t;
      // Logical subgroup 8 is native SIMD8. Word token*8+lane holds that lane's channel pair;
      // the block-read stride of 8 keeps adjacent lanes on consecutive SLM banks.
      const int8 a_lo = as_int8(intel_sub_group_block_read8(from->a[tt][0]));
      const int8 a_hi = as_int8(intel_sub_group_block_read8(from->a[tt][1]));
      const int8 e_lo = as_int8(intel_sub_group_block_read8(from->a[tt][2]));
      const int8 e_hi = as_int8(intel_sub_group_block_read8(from->a[tt][3]));
      const float mine = from->sums[0][tt * 8 + lane] + from->sums[1][tt * 8 + lane];
      const float8 total = (float8)(sub_group_broadcast(mine, 0), sub_group_broadcast(mine, 1), sub_group_broadcast(mine, 2),
                                    sub_group_broadcast(mine, 3), sub_group_broadcast(mine, 4), sub_group_broadcast(mine, 5),
                                    sub_group_broadcast(mine, 6), sub_group_broadcast(mine, 7));
      #pragma unroll
      for (uint c = 0; c < RS; ++c) {
        const int8 b_lo = as_int8(intel_sub_group_block_read8(from->b[rb + c][0]));
        const int8 b_hi = as_int8(intel_sub_group_block_read8(from->b[rb + c][1]));
        const float scale = from->coef[0][(rb + c) * 8 + lane];
        const float offset = from->coef[1][(rb + c) * 8 + lane];
        float8 product = intel_sub_group_f16_f16_matrix_mad_k16(a_lo, b_lo, (float8)(0.0f));
        product = intel_sub_group_f16_f16_matrix_mad_k16(a_hi, b_hi, product);
        product = intel_sub_group_f16_f16_matrix_mad_k16(e_lo, b_lo, product);
        product = intel_sub_group_f16_f16_matrix_mad_k16(e_hi, b_hi, product);
        acc[t][c] = fma(product, (float8)(scale), acc[t][c]);
        acc[t][c] = fma(total, (float8)(offset), acc[t][c]);
      }
    }
    barrier(CLK_LOCAL_MEM_FENCE);  // single SLM buffer: reads of this step end before the next step rewrites it
  }

  #pragma unroll
  for (uint t = 0; t < TS; ++t) {
    const uint token = token0 + (tb + t) * 8;
    if (token >= m) break;
    const uint live = min(m - token, 8u);
    #pragma unroll
    for (uint c = 0; c < RS; ++c) {
      // The eight lanes are eight consecutive rows (n and row0 are multiples of 128): a block write per token.
      global float* out = y + row0 + (rb + c) * 8;
      float values[8];
      vstore8(acc[t][c], 0, values);
      for (uint i = 0; i < live; ++i) intel_sub_group_block_write((global uint*)(out + (size_t)(token + i) * n), as_uint(values[i]));
    }
  }
}

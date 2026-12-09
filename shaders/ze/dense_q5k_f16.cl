// ze-options: -cl-intel-greater-than-4GB-buffer-required -cl-intel-256-GRF-per-thread
// A batch's Q5_K projection on the matrix engine with FP16 activations (f16_pack: each token's k
// values together) and their FP16 rounding errors (low), multiplied by the same weights in the same
// pass. y[token * n + row]; n a multiple of 128, k of 256. The 5-bit q is exact in FP16; a value is
// q * (d * scale) - dmin * min per 32, so the activations' sum per 32 gives the minimum's share.
// Work-group of 16 subgroups of 8 = 64 tokens x 128 rows, k in steps of 32 (one sub-block), double
// buffered in SLM. Each step every subgroup decodes one row tile (lane = row) into ready B operands
// and copies one token tile's values or errors (with their sums) into SLM, then multiplies 4 token
// tiles by 2 row tiles from SLM: each weight is decoded once per 64 tokens. Grid (m / 64, n / 128).
// A block of 256 values is 176 bytes: f16 d and dmin, 12 bytes of 6-bit scales and mins, 32 bytes
// of fifth bits (bit s of byte i is value i of sub-block s), then 32 words of nibbles; sub-blocks
// 2p and 2p+1 are the low and high nibbles of words 8p..8p+7.
#pragma OPENCL EXTENSION cl_intel_subgroup_matrix_multiply_accumulate : enable
#pragma OPENCL EXTENSION cl_khr_fp16 : enable
#pragma OPENCL EXTENSION cl_intel_subgroups : enable
#pragma OPENCL EXTENSION cl_intel_subgroup_local_block_io : enable
#define TS 4  // token tiles per subgroup
#define RS 2  // row tiles per subgroup

// SLM of one step. b: per row tile, the low and high B operands (dword i * 8 + l = k-pair i of row l).
// a: per token tile, values low/high and errors low/high (dword i * 8 + l = k-pair l of token i).
// coef: d * scale and -dmin * min per row. sums: per token, its values' and its errors' sum.
typedef struct {
  uint b[16][2][64];
  uint a[8][4][64];
  float coef[2][128];
  float sums[2][64];
} Step;

__attribute__((intel_reqd_sub_group_size(8), reqd_work_group_size(128, 1, 1)))
kernel void dense_q5k_f16(global const uint* restrict words, global const uint* restrict low, global const uchar* restrict weights, global float* restrict y,
                          uint m, uint k, uint n) {
  local Step slm[2];
  const uint sg = get_sub_group_id(), lane = get_sub_group_local_id();
  const uint token0 = get_group_id(0) * 64, row0 = get_group_id(1) * 128, steps = k / 32;
  // 0x3C00 is 1.0 in FP16: the product with ones sums the activations.
  const int8 ones = as_int8((uint8)(0x3C003C00u));
  // Copy role: token tile sg % 8, values (sg < 8) or errors. Lane i: token i's row (past m: the last).
  const uint ct = sg % 8, ca = sg / 8;
  global const uint* src = (ca ? low : words) + (size_t)min(token0 + ct * 8 + lane, m - 1) * (k / 2);
  // Decode role: row tile sg, lane = row.
  global const uchar* wrow = weights + (size_t)(row0 + sg * 8 + lane) * (k / 256) * 176;
  // Compute role: token tiles tb .. tb + 3, row tiles rb, rb + 1.
  const uint tb = (sg % 2) * TS, rb = (sg / 2) * RS;
  float8 acc[TS][RS];
  #pragma unroll
  for (uint t = 0; t < TS; ++t)
    #pragma unroll
    for (uint c = 0; c < RS; ++c) acc[t][c] = (float8)(0.0f);

  // Registers of the step being prepared.
  uint lo[8], hi[8];
  uint8 raw, fifth;
  uint scales;
  // A block's header (d and dmin, then the scale words) and fifth bits serve its 8 steps and its nibble words
  // 2 steps each: they are read when the block or the pair of steps begins, and kept.
  uint4 header;
  uint8 fifth_bits, nibbles;
  #define LOAD(s)                                                                                       \
    {                                                                                                   \
      _Pragma("unroll") for (uint i = 0; i < 8; ++i) {                                                  \
        const uint2 v = intel_sub_group_block_read2((global const uint*)sub_group_broadcast((ulong)(src + (s) * 16), i)); \
        lo[i] = v.x;                                                                                    \
        hi[i] = v.y;                                                                                    \
      }                                                                                                 \
      global const uchar* block = wrow + ((s) / 8) * 176;                                               \
      const uint j = (s) % 8;                                                                           \
      if (j == 0) {                                                                                     \
        header = vload4(0, (global const uint*)block);                                                  \
        fifth_bits = vload8(0, (global const uint*)(block + 16));                                       \
      }                                                                                                 \
      if ((j & 1) == 0) nibbles = vload8(0, (global const uint*)(block + 48 + (j / 2) * 32));          \
      const uint3 packed = header.yzw;                                                                  \
      uint step, minimum;                                                                               \
      if (j < 4) {                                                                                      \
        step = (packed.x >> (8 * j)) & 63u;                                                             \
        minimum = (packed.y >> (8 * j)) & 63u;                                                          \
      } else {                                                                                          \
        const uint sh = 8 * (j - 4), byte = (packed.z >> sh) & 255u;                                    \
        step = (byte & 15u) | (((packed.x >> sh) >> 6 & 3u) << 4);                                     \
        minimum = (byte >> 4) | (((packed.y >> sh) >> 6 & 3u) << 4);                                    \
      }                                                                                                 \
      scales = step | (minimum << 8);                                                                   \
      raw = nibbles >> (4 * (j & 1));                                                                   \
      fifth = fifth_bits >> j;                                                                          \
    }
  // Writes the prepared step to SLM buffer `buf`.
  #define STORE(buf)                                                                                    \
    {                                                                                                   \
      local Step* to = &slm[buf];                                                                       \
      const uint8 q = (raw & 0x0F0F0F0Fu) | ((fifth & 0x01010101u) << 4);                              \
      uint right[16];                                                                                   \
      _Pragma("unroll") for (uint w = 0; w < 8; ++w)                                                    \
        vstore2(as_uint2(convert_half4(as_uchar4(((const uint*)&q)[w]))), w, right);                    \
      intel_sub_group_block_write8(to->b[sg][0], vload8(0, right));                                     \
      intel_sub_group_block_write8(to->b[sg][1], vload8(1, right));                                     \
      const float d = convert_float(as_half2(header.x).x), dmin = convert_float(as_half2(header.x).y); \
      to->coef[0][sg * 8 + lane] = d * (float)(scales & 255u);                                          \
      to->coef[1][sg * 8 + lane] = -dmin * (float)(scales >> 8);                                        \
      const uint8 l8 = vload8(0, lo), h8 = vload8(0, hi);                                               \
      intel_sub_group_block_write8(to->a[ct][2 * ca], l8);                                              \
      intel_sub_group_block_write8(to->a[ct][2 * ca + 1], h8);                                          \
      float8 sum = intel_sub_group_f16_f16_matrix_mad_k16(as_int8(l8), ones, (float8)(0.0f));           \
      sum = intel_sub_group_f16_f16_matrix_mad_k16(as_int8(h8), ones, sum);                             \
      /* Element i of every lane is token i's sum: lane i keeps its own. */                             \
      float mine = sum.s0;                                                                              \
      mine = lane == 1 ? sum.s1 : mine;                                                                 \
      mine = lane == 2 ? sum.s2 : mine;                                                                 \
      mine = lane == 3 ? sum.s3 : mine;                                                                 \
      mine = lane == 4 ? sum.s4 : mine;                                                                 \
      mine = lane == 5 ? sum.s5 : mine;                                                                 \
      mine = lane == 6 ? sum.s6 : mine;                                                                 \
      mine = lane == 7 ? sum.s7 : mine;                                                                 \
      to->sums[ca][ct * 8 + lane] = mine;                                                               \
    }

  LOAD(0);
  STORE(0);
  barrier(CLK_LOCAL_MEM_FENCE);
  #pragma nounroll
  for (uint s = 0; s < steps; ++s) {
    const uint buf = s & 1;
    const bool more = s + 1 < steps;
    // The next step's global loads go out before this step's products.
    if (more) LOAD(s + 1);
    local const Step* from = &slm[buf];
    int8 b_lo[RS], b_hi[RS];
    float scale[RS], offset[RS];
    #pragma unroll
    for (uint c = 0; c < RS; ++c) {
      b_lo[c] = as_int8(intel_sub_group_block_read8(from->b[rb + c][0]));
      b_hi[c] = as_int8(intel_sub_group_block_read8(from->b[rb + c][1]));
      scale[c] = from->coef[0][(rb + c) * 8 + lane];
      offset[c] = from->coef[1][(rb + c) * 8 + lane];
    }
    #pragma unroll
    for (uint t = 0; t < TS; ++t) {
      const uint tt = tb + t;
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
        float8 product = intel_sub_group_f16_f16_matrix_mad_k16(a_lo, b_lo[c], (float8)(0.0f));
        product = intel_sub_group_f16_f16_matrix_mad_k16(a_hi, b_hi[c], product);
        product = intel_sub_group_f16_f16_matrix_mad_k16(e_lo, b_lo[c], product);
        product = intel_sub_group_f16_f16_matrix_mad_k16(e_hi, b_hi[c], product);
        acc[t][c] = fma(product, (float8)(scale[c]), acc[t][c]);
        acc[t][c] = fma(total, (float8)(offset[c]), acc[t][c]);
      }
    }
    if (more) STORE(buf ^ 1);
    // Buffer buf is read by everyone and buffer buf ^ 1 written before either is reused.
    barrier(CLK_LOCAL_MEM_FENCE);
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

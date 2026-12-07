// ze-options: -cl-intel-greater-than-4GB-buffer-required -cl-intel-256-GRF-per-thread
// A batch's Q5_K projection on the matrix engine with FP16 activations (f16_pack: each token's k
// values together). y[token * n + row], n a multiple of 8. The 5-bit q is exact in FP16; a value is
// q * (d * scale) - dmin * min per 32, so a second multiply by ones gives the activations' sum for
// the minimum. One subgroup of 8 takes eight tokens and 32 rows (four column tiles, lane = row), so each
// activation load serves 32 rows; that needs 256 registers per thread (the ze-options line) to avoid spills.
// low holds the activations' FP16 rounding errors, multiplied by the same weights in the same pass.
// Grid: (m / 8, n / 256). A block of 256 values is 176 bytes: f16 d and dmin, 12 bytes of 6-bit
// scales and mins, 32 bytes of fifth bits (bit s of byte i is value i of sub-block s), then 32 words
// of nibbles; sub-blocks 2p and 2p+1 are the low and high nibbles of words 8p..8p+7.
#pragma OPENCL EXTENSION cl_intel_subgroup_matrix_multiply_accumulate : enable
#pragma OPENCL EXTENSION cl_khr_fp16 : enable
#pragma OPENCL EXTENSION cl_intel_subgroups : enable
#define CT 4
__attribute__((intel_reqd_sub_group_size(8), reqd_work_group_size(64, 1, 1)))
kernel void dense_q5k_f16(global const uint* restrict words, global const uint* restrict low, global const uchar* restrict weights, global float* restrict y,
                          uint m, uint k, uint n) {
  const uint token = get_group_id(0) * 8, lane = get_sub_group_local_id();
  const uint first = get_group_id(1) * (64 * CT) + get_sub_group_id() * (8 * CT);
  if (token >= m || first >= n) return;
  const uint live = min(m - token, 8u);
  const uint row_words = k / 2, last = token + live - 1;
  float8 sums[CT];
  #pragma unroll
  for (uint c = 0; c < CT; ++c) sums[c] = (float8)(0.0f);
  const size_t row_bytes = (size_t)(k / 256) * 176;
  // 0x3C00 is 1.0 in FP16: the product with ones sums the activations.
  const int8 ones = as_int8((uint8)(0x3C003C00u));
  // Lane i: addresses of token i's activations and their FP16 errors at step (b, j); each step broadcasts
  // one lane per token as the uniform address of a block read.
  const size_t own = (size_t)min(token + lane, last) * row_words;
  global const uint* wat = words + own;
  global const uint* lat = low + own;
  #pragma nounroll
  for (uint b = 0; b < k / 256; ++b) {
    float d[CT], dmin[CT];
    uint3 packed[CT];
    #pragma unroll
    for (uint c = 0; c < CT; ++c) {
      if (first + c * 8 >= n) continue;
      global const uchar* block = weights + (size_t)(first + c * 8 + lane) * row_bytes + b * 176;
      d[c] = vload_half(0, (global const half*)block);
      dmin[c] = vload_half(0, (global const half*)(block + 2));
      packed[c] = vload3(0, (global const uint*)(block + 4));
    }
    #pragma nounroll
    for (uint j = 0; j < 8; ++j) {
      uint a_lo[8], a_hi[8], e_lo[8], e_hi[8];
      #pragma unroll
      for (uint i = 0; i < 8; ++i) {
        // One block read each per token: 16 words, lane l gets words l and 8 + l.
        const uint2 v = intel_sub_group_block_read2((global const uint*)sub_group_broadcast((ulong)wat, i));
        const uint2 e = intel_sub_group_block_read2((global const uint*)sub_group_broadcast((ulong)lat, i));
        a_lo[i] = v.x;
        a_hi[i] = v.y;
        e_lo[i] = e.x;
        e_hi[i] = e.y;
      }
      wat += 16;
      lat += 16;
      const int8 left_lo = as_int8(vload8(0, a_lo)), left_hi = as_int8(vload8(0, a_hi));
      const int8 error_lo = as_int8(vload8(0, e_lo)), error_hi = as_int8(vload8(0, e_hi));
      float8 total = intel_sub_group_f16_f16_matrix_mad_k16(left_lo, ones, (float8)(0.0f));
      total = intel_sub_group_f16_f16_matrix_mad_k16(left_hi, ones, total);
      total = intel_sub_group_f16_f16_matrix_mad_k16(error_lo, ones, total);
      total = intel_sub_group_f16_f16_matrix_mad_k16(error_hi, ones, total);
      #pragma unroll
      for (uint c = 0; c < CT; ++c) {
        if (first + c * 8 >= n) continue;
        uint step, minimum;
        if (j < 4) {
          step = (packed[c].x >> (8 * j)) & 63u;
          minimum = (packed[c].y >> (8 * j)) & 63u;
        } else {
          const uint s = 8 * (j - 4), byte = (packed[c].z >> s) & 255u;
          step = (byte & 15u) | (((packed[c].x >> s) >> 6 & 3u) << 4);
          minimum = (byte >> 4) | (((packed[c].y >> s) >> 6 & 3u) << 4);
        }
        global const uchar* block = weights + (size_t)(first + c * 8 + lane) * row_bytes + b * 176;
        const uint8 raw = vload8(0, (global const uint*)(block + 48 + (j / 2) * 32)) >> (4 * (j & 1));
        const uint8 fifth = vload8(0, (global const uint*)(block + 16));
        const uint8 q = (raw & 0x0F0F0F0Fu) | (((fifth >> j) & 0x01010101u) << 4);
        uint right[16];
        #pragma unroll
        for (uint w = 0; w < 8; ++w)
          vstore2(as_uint2(convert_half4(as_uchar4(((const uint*)&q)[w]))), w, right);
        float8 product = intel_sub_group_f16_f16_matrix_mad_k16(left_lo, as_int8(vload8(0, right)), (float8)(0.0f));
        product = intel_sub_group_f16_f16_matrix_mad_k16(left_hi, as_int8(vload8(1, right)), product);
        product = intel_sub_group_f16_f16_matrix_mad_k16(error_lo, as_int8(vload8(0, right)), product);
        product = intel_sub_group_f16_f16_matrix_mad_k16(error_hi, as_int8(vload8(1, right)), product);
        sums[c] = fma(product, (float8)(d[c] * (float)step), sums[c]);
        sums[c] = fma(total, (float8)(-dmin[c] * (float)minimum), sums[c]);
      }
    }
  }
  #pragma unroll
  for (uint c = 0; c < CT; ++c) {
    const uint row = first + c * 8 + lane;
    if (row < n) {
      float values[8];
      vstore8(sums[c], 0, values);
      for (uint i = 0; i < live; ++i) {
        const size_t at = (size_t)(token + i) * n + row;
        y[at] = values[i];
      }
    }
  }
}

// ze-options:
// Stateful addressing: words, low, q8, scales and y are each under 4 GB (qwen4_ze_prefill.cpp checks the activations).
// A batch's Q8_0 projection on the matrix engine, each activation split into an FP16 value (words) and
// its FP16 rounding error (low), both multiplied by the same weights: close to FP32, and the int8
// weights are exact in FP16. The scale per 32 values is applied in FP32. y[token * n + row], then the
// hyper-connection epilogue: every value times `scale`, and rows below `rank` through SiLU.
// Weights: n rows of k int8 (row-major); scales: n rows of k / 32 halves.
// A workgroup of eight subgroups of 8 takes eight tokens and 16 rows (two column tiles, lane = row);
// subgroup s takes the 32-value sub-blocks s, s + 8, ... of k, and the eight partial sums are added in
// SLM in subgroup order. Rows past n repeat the last row and are not stored, so n needs no padding.
// Grid: ((n + 15) / 16, (m + 7) / 8): row groups first, so the groups in flight share a token tile's
// activations (which outgrow the cache in long chunks) rather than the smaller matrix.
#pragma OPENCL EXTENSION cl_intel_subgroup_matrix_multiply_accumulate : enable
#pragma OPENCL EXTENSION cl_khr_fp16 : enable
#pragma OPENCL EXTENSION cl_intel_subgroups : enable
#pragma OPENCL EXTENSION cl_intel_subgroup_local_block_io : enable
#define CT 2
#define PARTS 8
__attribute__((intel_reqd_sub_group_size(8), reqd_work_group_size(64, 1, 1)))
kernel void dense_q8_f16(global const uint* restrict words, global const uint* restrict low, global const uint* restrict q8,
                         global const half* restrict scales, global float* restrict y, uint m, uint k, uint n, uint rank,
                         float scale) {
  local float partial[PARTS][CT][64];
  const uint token = get_group_id(1) * 8, lane = get_sub_group_local_id(), part = get_sub_group_id();
  const uint first = get_group_id(0) * (8 * CT);
  const uint live = min(m - token, 8u), last = token + live - 1, row_words = k / 2, subs = k / 32;
  float8 sums[CT];
  uint rows[CT];
  #pragma unroll
  for (uint c = 0; c < CT; ++c) {
    sums[c] = (float8)(0.0f);
    rows[c] = min(first + c * 8 + lane, n - 1);
  }
  // Lane i: addresses of token i's activations and their FP16 errors at sub-block j; each step broadcasts
  // one lane per token as the uniform address of a block read.
  // Word offsets (32-bit: the buffers are under 4 GB), not stepped pointers, so the addressing stays stateful.
  uint at = min(token + lane, last) * row_words + part * 16;
  #pragma nounroll
  for (uint j = part; j < subs; j += PARTS) {
    uint a_lo[8], a_hi[8], e_lo[8], e_hi[8];
    #pragma unroll
    for (uint i = 0; i < 8; ++i) {
      // One block read each per token: 16 words, lane l gets words l and 8 + l.
      const uint offset = sub_group_broadcast(at, i);
      const uint2 v = intel_sub_group_block_read2(words + offset);
      const uint2 e = intel_sub_group_block_read2(low + offset);
      a_lo[i] = v.x;
      a_hi[i] = v.y;
      e_lo[i] = e.x;
      e_hi[i] = e.y;
    }
    at += PARTS * 16;
    const int8 left_lo = as_int8(vload8(0, a_lo)), left_hi = as_int8(vload8(0, a_hi));
    const int8 error_lo = as_int8(vload8(0, e_lo)), error_hi = as_int8(vload8(0, e_hi));
    // Both row tiles' weights and scales go out before either's products, so the second tile's loads overlap the first's.
    uint8 loaded[CT];
    float factor[CT];
    #pragma unroll
    for (uint c = 0; c < CT; ++c) {
      loaded[c] = vload8(0, q8 + rows[c] * (k / 4) + j * 8);
      factor[c] = vload_half(rows[c] * subs + j, scales);
    }
    #pragma unroll
    for (uint c = 0; c < CT; ++c) {
      // The row's 32 int8 weights as FP16, two to a dword: values 0-15, then 16-31.
      const uint8 q = loaded[c];
      uint right[16];
      #pragma unroll
      for (uint w = 0; w < 8; ++w) vstore2(as_uint2(convert_half4(as_char4(((const uint*)&q)[w]))), w, right);
      float8 product = intel_sub_group_f16_f16_matrix_mad_k16(left_lo, as_int8(vload8(0, right)), (float8)(0.0f));
      product = intel_sub_group_f16_f16_matrix_mad_k16(left_hi, as_int8(vload8(1, right)), product);
      product = intel_sub_group_f16_f16_matrix_mad_k16(error_lo, as_int8(vload8(0, right)), product);
      product = intel_sub_group_f16_f16_matrix_mad_k16(error_hi, as_int8(vload8(1, right)), product);
      sums[c] = fma(product, (float8)(factor[c]), sums[c]);
    }
  }
  // Lane l's sums[c] holds row first + 8c + l for tokens 0..7. They go to SLM transposed, element t * 8 + l (one
  // block write per token), so a later subgroup holds one token and eight consecutive rows.
  #pragma unroll
  for (uint c = 0; c < CT; ++c) {
    #pragma unroll
    for (uint t = 0; t < 8; ++t) intel_sub_group_block_write((local uint*)&partial[part][c][t * 8], as_uint(sums[c][t]));
  }
  barrier(CLK_LOCAL_MEM_FENCE);
  const uint id = get_local_id(0), t = id / 8, l = id % 8;
  #pragma unroll
  for (uint c = 0; c < CT; ++c) {
    float total = partial[0][c][id];
    #pragma unroll
    for (uint p = 1; p < PARTS; ++p) total += partial[p][c][id];
    const uint row = first + c * 8 + l;
    const float v = total * scale;
    if (t >= live) continue;
    const float out = row < rank ? v / (1.0f + exp(-v)) : v;
    const uint at_y = (token + t) * n + first + c * 8;
    // A tile wholly inside the matrix (uniform) is one block write; the last one, when n is not a multiple of 16,
    // stores the rows it has.
    if (first + c * 8 + 8 <= n) intel_sub_group_block_write((global uint*)(y + at_y), as_uint(out));
    else if (row < n) y[at_y + l] = out;
  }
}

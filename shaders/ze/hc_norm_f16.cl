// ze-options:
// Stateful addressing: x, w, words, low and norms are each under 4 GB.
// Qwen4 per-stream RMS norm of a batch, straight into the matrix engine's FP16 operands: hc_norm and
// f16_pack in one pass. One group of 128 per (token, stream) row; groups past `streams` are later tokens.
// norms[row] = r = rsqrt(sum(x^2) / width + epsilon), summed exactly as hc_norm sums it, so the
// batched up projection can rebuild normed values x * r * w for the stream mix bit for bit.
// words: the normed values (x * r) * w as FP16 pairs, each token's row together (f16_pack's layout);
// flags bit 1: also their FP16 rounding errors v - FP16(v), as FP16, into low.
#pragma OPENCL EXTENSION cl_khr_fp16 : enable
#pragma OPENCL EXTENSION cl_intel_subgroups : enable
#pragma OPENCL EXTENSION cl_intel_subgroups_long : enable
__attribute__((intel_reqd_sub_group_size(16), reqd_work_group_size(128, 1, 1)))
kernel void hc_norm_f16(global const float* x, global const float* w, global uint* words, global uint* low,
                        global float* norms, uint width, float epsilon, uint streams, uint flags) {
  const uint row = get_group_id(0), base = row * width, lane = get_local_id(0);
  // The subgroup's lanes take consecutive values (pairs), so the loads and stores below are block reads and
  // writes at the subgroup's first one, `lane - sub`: lane l gets the same value (pair) it would load itself.
  // width is a multiple of 32 (the model requires it), so whole subgroups take each loop trip.
  const uint sub = get_sub_group_local_id();
  global const float* wr = w + (row % streams) * width;
  global const float* xr = x + base;
  // Each work-item sums its values i = lane, lane + 128, ... in order, 16 loads at once (as hc_norm).
  float square = 0.0f;
  uint i = lane;
  #pragma nounroll
  for (; i + 15 * 128 < width; i += 16 * 128) {
    float v[16];
    #pragma unroll
    for (uint j = 0; j < 16; ++j) v[j] = as_float(intel_sub_group_block_read((global const uint*)(xr + i - sub + j * 128)));
    #pragma unroll
    for (uint j = 0; j < 16; ++j) square += v[j] * v[j];
  }
  #pragma nounroll
  for (; i < width; i += 128) square += xr[i] * xr[i];
  local float partial[8];
  const float sum = sub_group_reduce_add(square);
  if (get_sub_group_local_id() == 0) partial[get_sub_group_id()] = sum;
  barrier(CLK_LOCAL_MEM_FENCE);
  float total = 0.0f;
  // 128 work-items are 8 subgroups of 16: a constant count, unrolled, reads the partials in one SLM block and adds
  // them in the same order.
  #pragma unroll
  for (uint s = 0; s < 8; ++s) total += partial[s];
  const float scale = native_rsqrt(total / (float)width + epsilon);
  if (lane == 0) norms[row] = scale;
  // Pair p of the row: values 2p and 2p + 1, eight pairs per work-item in flight.
  global uint* out = words + base / 2;
  global half* error = (global half*)(low + base / 2);
  #define PACK(at, v)                                                            \
    {                                                                            \
      half rounded[2];                                                           \
      vstore_half2(v, 0, rounded);                                               \
      out[at] = as_uint(vload2(0, rounded));                                     \
      if (flags & 2) vstore_half2(v - vload_half2(0, rounded), at, error);       \
    }
  // As PACK, with block writes at the subgroup's first pair `at`: lane l writes pair at + l.
  #define PACK_BLOCK(at, v)                                                            \
    {                                                                                \
      half rounded[2];                                                               \
      vstore_half2(v, 0, rounded);                                                   \
      intel_sub_group_block_write(out + (at), as_uint(vload2(0, rounded)));          \
      if (flags & 2) {                                                               \
        half2 e;                                                                     \
        vstore_half2(v - vload_half2(0, rounded), 0, (half*)&e);                     \
        intel_sub_group_block_write(low + base / 2 + (at), as_uint(e));              \
      }                                                                              \
    }
  uint p = lane;
  #pragma nounroll
  for (; p + 7 * 128 < width / 2; p += 8 * 128) {
    float2 v[8];
    #pragma unroll
    for (uint j = 0; j < 8; ++j)
      v[j] = as_float2(intel_sub_group_block_read_ul((global const ulong*)xr + p - sub + j * 128)) * scale *
             as_float2(intel_sub_group_block_read_ul((global const ulong*)wr + p - sub + j * 128));
    #pragma unroll
    for (uint j = 0; j < 8; ++j) PACK_BLOCK(p - sub + j * 128, v[j]);
  }
  #pragma nounroll
  for (; p < width / 2; p += 128) {
    const float2 v = vload2(p, xr) * scale * vload2(p, wr);
    PACK(p, v);
  }
}

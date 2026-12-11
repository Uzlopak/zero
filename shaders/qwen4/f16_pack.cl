// ze-options:
// Stateful addressing: x, up, words and low are each under 4 GB (qwen4_ze_prefill.cpp checks the prefill buffers).
// FP32 activations to FP16 pairs for the matrix engine, each token's row together. flags bit 0:
// the input is SiLU(x) * up. flags bit 1: also the rounding error of each value, v - FP16(v), as
// FP16 into low (the same layout as words).
// One work-item per pair; the global size is the number of pairs, a multiple of the work-group size (128).
// A subgroup's eight pairs are 8 consecutive words of words and low: one block write each.
#pragma OPENCL EXTENSION cl_khr_fp16 : enable
#pragma OPENCL EXTENSION cl_intel_subgroups : enable
__attribute__((intel_reqd_sub_group_size(8), reqd_work_group_size(128, 1, 1)))
kernel void f16_pack(global const float2* restrict x, global const float2* restrict up, global uint* restrict words,
                     global uint* restrict low, uint flags) {
  const uint i = get_global_id(0), first = i - get_sub_group_local_id();
  float2 v = x[i];
  if (flags & 1) v = v * native_recip(1.0f + native_exp(-v)) * up[i];
  half rounded[2];
  vstore_half2(v, 0, rounded);
  const uint pair = as_uint(vload2(0, rounded));
  intel_sub_group_block_write(words + first, pair);
  if (flags & 2) {
    half error[2];
    vstore_half2(v - vload_half2(0, rounded), 0, error);
    intel_sub_group_block_write(low + first, as_uint(vload2(0, error)));
  }
}

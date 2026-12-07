// FP32 activations to FP16 pairs for the matrix engine, each token's row together. flags bit 0:
// the input is SiLU(x) * up. flags bit 1: also the rounding error of each value, v - FP16(v), as
// FP16 into low (the same layout as words).
// One work-item per pair; the global size is the number of pairs.
__attribute__((intel_reqd_sub_group_size(16), reqd_work_group_size(16, 1, 1)))
kernel void f16_pack(global const float2* x, global const float2* up, global uint* words, global uint* low, uint flags) {
  const uint i = get_global_id(0);
  float2 v = x[i];
  if (flags & 1) v = v * native_recip(1.0f + native_exp(-v)) * up[i];
  half rounded[2];
  vstore_half2(v, 0, rounded);
  words[i] = as_uint(vload2(0, rounded));
  if (flags & 2) vstore_half2(v - vload_half2(0, rounded), i, (global half*)low);
}

// ze-options:
// Every buffer is under 4 GB. The values and their errors use exactly f16_pack's rounding.
// Per eight-token tile and 32 channels: 64 words for channels 0..15, then 64 for 16..31.
// Within either half, word token*8+lane holds that token's channel pair for native SIMD8 lane.
// For channel c, c/2 is its word index in the input row and c&1 selects the FP16 half.
#pragma OPENCL EXTENSION cl_khr_fp16 : enable
#pragma OPENCL EXTENSION cl_intel_subgroups : enable
__attribute__((intel_reqd_sub_group_size(8), reqd_work_group_size(128, 1, 1)))
kernel void f16_pack_tiled(global const float2* restrict x, global uint* restrict words,
                          global uint* restrict low, uint m, uint k) {
  const uint i = get_global_id(0), token = i / (k / 2), pair = i % (k / 2);
  const float2 v = x[min(token, m - 1) * (k / 2) + pair];
  const uint at = (token / 8) * (k * 4) + (pair / 16) * 128 + (pair % 16 / 8) * 64
                  + (token % 8) * 8 + pair % 8;
  half rounded[2], error[2];
  vstore_half2(v, 0, rounded);
  vstore_half2(v - vload_half2(0, rounded), 0, error);
  const uint first = at - get_sub_group_local_id();
  intel_sub_group_block_write(words + first, as_uint(vload2(0, rounded)));
  intel_sub_group_block_write(low + first, as_uint(vload2(0, error)));
}

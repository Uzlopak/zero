// ze-options:
// Every buffer is under 4 GB. The values and their errors use exactly f16_pack's rounding.
// Per eight-token tile and 32 channels: 64 words for channels 0..15, then 64 for 16..31.
// Within either half, token t holds its 16 channels in order from half t*16: channel c is in word c/2, and c&1
// selects the FP16 half. A block read gives lane l of SIMD8 the channels l, l+8, l+16 and l+24.
// One subgroup packs 4 rows of a 32-channel block, so that its stores fill whole cache lines; a half-written line would
// be read from memory first. Groups: ceil(m / 4 * k / 512).
#pragma OPENCL EXTENSION cl_khr_fp16 : enable
#pragma OPENCL EXTENSION cl_intel_subgroups : enable
#pragma OPENCL EXTENSION cl_intel_subgroups_short : enable
__attribute__((intel_reqd_sub_group_size(8), reqd_work_group_size(128, 1, 1)))
kernel void f16_pack_tiled(global const float* restrict x, global uint* restrict words,
                          global uint* restrict low, uint m, uint k) {
  const uint unit = get_global_id(0) / 8, blocks = k / 32, token = unit / blocks * 4, block = unit % blocks;
  if (token >= ((m + 7) & ~7u)) return;
  ushort2 value[2][4], error[2][4];
  #pragma unroll
  for (uint t = 0; t < 4; ++t) {
    const float4 v = as_float4(intel_sub_group_block_read4(
        (global const uint*)(x + min(token + t, m - 1) * k + block * 32)));
    const half4 h = convert_half4(v), e = convert_half4(v - convert_float4(h));
    value[0][t] = as_ushort2(h.lo); value[1][t] = as_ushort2(h.hi);
    error[0][t] = as_ushort2(e.lo); error[1][t] = as_ushort2(e.hi);
  }
  const uint at = (token / 8) * (k * 4) + block * 128 + (token % 8) * 8;
  #pragma unroll
  for (uint i = 0; i < 2; ++i) {
    intel_sub_group_block_write_us8((global ushort*)(words + at + i * 64), (ushort8)(value[i][0], value[i][1], value[i][2], value[i][3]));
    intel_sub_group_block_write_us8((global ushort*)(low + at + i * 64), (ushort8)(error[i][0], error[i][1], error[i][2], error[i][3]));
  }
}

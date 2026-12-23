// ze-options:
// Every buffer is under 4 GB. The values and their errors use exactly f16_pack's rounding.
// One SIMD8 subgroup packs a 32-channel block of an eight-token tile: 64 words for channels 0..15, then 64 for
// 16..31. Within either half, token t holds its 16 channels in order as FP16 at half t * 16. Each half is one
// 256-byte store: whole cache lines, which need not be read from memory before they are written.
// Grid (k / 512, m / 8). Rows from m to the end of the last tile repeat row m - 1.
#pragma OPENCL EXTENSION cl_khr_fp16 : enable
#pragma OPENCL EXTENSION cl_intel_subgroups : enable
#pragma OPENCL EXTENSION cl_intel_subgroups_short : enable
__attribute__((intel_reqd_sub_group_size(8), reqd_work_group_size(128, 1, 1)))
kernel void f16_pack_tiled(global const float* restrict x, global ushort* restrict words,
                          global ushort* restrict low, uint m, uint k) {
  const uint block = get_group_id(0) * 16 + get_sub_group_id(), tile = get_group_id(1);
  if (block >= k / 32) return;
  const uint at = tile * k * 8 + block * 256;
  ushort2 value[2][8], error[2][8];
  #pragma unroll
  for (uint t = 0; t < 8; ++t) {
    const float4 v = as_float4(intel_sub_group_block_read4(
        (global const uint*)(x + min(tile * 8 + t, m - 1) * k + block * 32)));
    const half4 h = convert_half4(v), e = convert_half4(v - convert_float4(h));
    value[0][t] = as_ushort2(h.lo); value[1][t] = as_ushort2(h.hi);
    error[0][t] = as_ushort2(e.lo); error[1][t] = as_ushort2(e.hi);
  }
  #pragma unroll
  for (uint i = 0; i < 2; ++i) {
    intel_sub_group_block_write_us16(words + at + i * 128, (ushort16)(value[i][0], value[i][1], value[i][2], value[i][3],
        value[i][4], value[i][5], value[i][6], value[i][7]));
    intel_sub_group_block_write_us16(low + at + i * 128, (ushort16)(error[i][0], error[i][1], error[i][2], error[i][3],
        error[i][4], error[i][5], error[i][6], error[i][7]));
  }
}

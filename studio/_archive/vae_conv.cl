// ze-options:
// y = conv(x) + bias (+ y when add) with a 1x1 or 3x3 kernel, on the matrix engine. x is FP16 and y is FP32,
// both blocked by 16 channels with a zero border (vae_planes.hpp); stride is a row and plane one group, in
// pixels. The weights are dpas B tiles (pack_conv): an 8x8 tile of dwords is block-read so that lane l holds
// 16 inputs of output channel 2l (even tile) or 2l + 1 (odd tile). Eight neighbouring pixels of one input
// group are 256 contiguous bytes, which is the A operand (dword i * 8 + l = channels 2l, 2l + 1 of pixel i).
// Grid (ceil(width / 32), height, tiles of 16 outputs), one subgroup of 8: 32 pixels of a row by 16 channels.
// Stateful addressing: every buffer is under 4 GB.
#pragma OPENCL EXTENSION cl_intel_subgroup_matrix_multiply_accumulate : enable
#pragma OPENCL EXTENSION cl_khr_fp16 : enable
#pragma OPENCL EXTENSION cl_intel_subgroups : enable
#pragma OPENCL EXTENSION cl_intel_subgroups_long : enable
#define TP 4  // tiles of 8 pixels

__attribute__((intel_reqd_sub_group_size(8), reqd_work_group_size(8, 1, 1)))
kernel void vae_conv(global const uint* restrict x, global const uint* restrict weights, global const float* restrict bias,
                     global float* restrict y, uint width, uint stride, uint plane, uint groups, uint size, uint add) {
  const uint x0 = get_group_id(0) * (TP * 8), row = get_group_id(1), tile = get_group_id(2);
  const uint lane = get_sub_group_local_id();
  if (x0 >= width || groups == 0) return;
  const float8 zero = (float8)(0.0f);
  float8 even[TP], odd[TP];
  #pragma unroll
  for (uint t = 0; t < TP; ++t) { even[t] = zero; odd[t] = zero; }
  global const uint* w = weights + (size_t)tile * (size * size) * groups * 128;
  // A 3x3 kernel starts at the pixel above and left, which the border makes the buffer's own row `row`; a 1x1
  // kernel starts at the pixel itself.
  const uint margin = size == 3 ? 0u : 1u;
  for (uint tap = 0; tap < size * size; ++tap) {
    const uint first = (row + margin + tap / size) * stride + x0 + margin + tap % size;
    for (uint g = 0; g < groups; ++g) {
      global const uint* a = x + ((size_t)g * plane + first) * 8;
      const int8 b_even = as_int8(intel_sub_group_block_read8(w));
      const int8 b_odd = as_int8(intel_sub_group_block_read8(w + 64));
      w += 128;
      #pragma unroll
      for (uint t = 0; t < TP; ++t) {
        const int8 pixels = as_int8(intel_sub_group_block_read8(a + t * 64));
        even[t] = intel_sub_group_f16_f16_matrix_mad_k16(pixels, b_even, even[t]);
        odd[t] = intel_sub_group_f16_f16_matrix_mad_k16(pixels, b_odd, odd[t]);
      }
    }
  }
  // Lane l has channels 2l (even) and 2l + 1 (odd), so its 64-bit block write puts them in place among the
  // pixel's 16 floats.
  const float be = bias[tile * 16 + lane], bo = bias[tile * 16 + 8 + lane];
  global float* out = y + ((size_t)tile * plane + (size_t)(row + 1) * stride + x0 + 1) * 16;
  #pragma unroll
  for (uint t = 0; t < TP; ++t) {
    float e[8], o[8];
    vstore8(even[t] + be, 0, e);
    vstore8(odd[t] + bo, 0, o);
    #pragma unroll
    for (uint p = 0; p < 8; ++p) {
      if (x0 + t * 8 + p >= width) continue;
      global uint* at = (global uint*)(out + (size_t)(t * 8 + p) * 16);
      float2 value = (float2)(e[p], o[p]);
      if (add) value += as_float2(intel_sub_group_block_read_ul((global const ulong*)at));
      intel_sub_group_block_write_ul((global ulong*)at, as_ulong(value));
    }
  }
}

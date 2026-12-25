// ze-options:
// The FP16 convolution input from an FP32 tensor, both blocked (vae_planes.hpp), per pixel: mode 0 copies,
// 1 takes the RMS norm over the channels times gamma, 2 adds SiLU to that, 3 copies the nearest of an input
// half the size. Grid (ceil(width / 8), height): a subgroup takes eight pixels of a row one by one, lane l
// holding channels 2l and 2l + 1 of each group of 16. Stateful addressing: every buffer is under 4 GB.
#pragma OPENCL EXTENSION cl_khr_fp16 : enable
#pragma OPENCL EXTENSION cl_intel_subgroups : enable
#pragma OPENCL EXTENSION cl_intel_subgroups_long : enable
#define SG8 __attribute__((intel_reqd_sub_group_size(8), reqd_work_group_size(8, 1, 1)))

SG8 kernel void vae_prep(global const float* restrict x, global const float* restrict gamma, global uint* restrict y,
                         uint width, uint stride_in, uint plane_in, uint stride_out, uint plane_out, uint groups, uint mode) {
  const uint row = get_group_id(1), shift = mode == 3;
  for (uint column = get_group_id(0) * 8; column < min(width, (uint)get_group_id(0) * 8 + 8); ++column) {
    const size_t from = (size_t)((row >> shift) + 1) * stride_in + (column >> shift) + 1;
    const size_t to = (size_t)(row + 1) * stride_out + column + 1;
    float factor = 1.0f;
    if (mode == 1 || mode == 2) {
      float2 squares = 0.0f;
      for (uint g = 0; g < groups; ++g) {
        const float2 v = as_float2(intel_sub_group_block_read_ul((global const ulong*)(x + (g * (size_t)plane_in + from) * 16)));
        squares += v * v;
      }
      factor = rsqrt(sub_group_reduce_add(squares.x + squares.y) / (float)(groups * 16) + 1e-12f);
    }
    for (uint g = 0; g < groups; ++g) {
      float2 v = as_float2(intel_sub_group_block_read_ul((global const ulong*)(x + (g * (size_t)plane_in + from) * 16)));
      if (mode == 1 || mode == 2) v *= factor * as_float2(intel_sub_group_block_read_ul((global const ulong*)(gamma + g * 16)));
      if (mode == 2) v *= native_recip(1.0f + native_exp(-v));
      intel_sub_group_block_write(y + (g * (size_t)plane_out + to) * 8, as_uint(convert_half2_rte(v)));
    }
  }
}

// ze-options:
// The DupUp3D shortcut of one frame: output channel o of pixel (x, y) is input channel
// (((o * t + t - 1) * 2 + y % 2) * 2 + x % 2) / repeats of pixel (x / 2, y / 2). Both blocked FP32.
// Grid (width, height, output groups), lane l holding channels 2l and 2l + 1. Stateful addressing.
#pragma OPENCL EXTENSION cl_khr_fp16 : enable
#pragma OPENCL EXTENSION cl_intel_subgroups : enable
#pragma OPENCL EXTENSION cl_intel_subgroups_long : enable
#define SG8 __attribute__((intel_reqd_sub_group_size(8), reqd_work_group_size(8, 1, 1)))

SG8 kernel void vae_dup(global const float* restrict x, global float* restrict y, uint stride_in, uint plane_in,
                        uint stride_out, uint plane_out, uint temporal, uint repeats) {
  const uint column = get_group_id(0), row = get_group_id(1), g = get_group_id(2), lane = get_sub_group_local_id();
  const size_t from = (size_t)(row / 2 + 1) * stride_in + column / 2 + 1;
  float2 v;
  const uint o = g * 16 + 2 * lane;
  const uint k0 = (((o * temporal + temporal - 1) * 2 + row % 2) * 2 + column % 2) / repeats;
  const uint k1 = ((((o + 1) * temporal + temporal - 1) * 2 + row % 2) * 2 + column % 2) / repeats;
  v.x = x[((k0 / 16) * (size_t)plane_in + from) * 16 + k0 % 16];
  v.y = x[((k1 / 16) * (size_t)plane_in + from) * 16 + k1 % 16];
  intel_sub_group_block_write_ul((global ulong*)(y + (g * (size_t)plane_out + (size_t)(row + 1) * stride_out + column + 1) * 16),
                                 as_ulong(v));
}

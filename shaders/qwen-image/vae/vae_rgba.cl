// ze-options:
// The decoder's four blocked FP32 channels, (v + 1) / 2 clamped to [0, 1], as RGBA8 pixels.
// Grid (ceil(width / 8), height), a lane per pixel. Stateful addressing.
#pragma OPENCL EXTENSION cl_khr_fp16 : enable
#pragma OPENCL EXTENSION cl_intel_subgroups : enable
#pragma OPENCL EXTENSION cl_intel_subgroups_long : enable
#define SG8 __attribute__((intel_reqd_sub_group_size(8), reqd_work_group_size(8, 1, 1)))

SG8 kernel void vae_rgba(global const float* restrict x, global uint* restrict pixels, uint width, uint stride) {
  const uint column = get_group_id(0) * 8 + get_sub_group_local_id(), row = get_group_id(1);
  if (column >= width) return;
  const float4 v = vload4(0, x + ((size_t)(row + 1) * stride + column + 1) * 16);
  pixels[(size_t)row * width + column] = as_uint(convert_uchar4(clamp((v + 1.0f) * 0.5f, 0.0f, 1.0f) * 255.0f + 0.5f));
}

// ze-options:
// The planar diffusion latent [channel][row][column], de-normalized per channel, as the blocked FP16 input of the
// first convolution. statistics: 64 means then 64 deviations, as far as there are channels (a multiple of 16).
// Grid (ceil(width / 8), height, channels), a lane per pixel. Stateful addressing.
#pragma OPENCL EXTENSION cl_khr_fp16 : enable
#pragma OPENCL EXTENSION cl_intel_subgroups : enable
#pragma OPENCL EXTENSION cl_intel_subgroups_long : enable
#define SG8 __attribute__((intel_reqd_sub_group_size(8), reqd_work_group_size(8, 1, 1)))

SG8 kernel void vae_latent(global const float* restrict latent, global const float* restrict mean,
                           global const float* restrict deviation, global half* restrict y, uint width, uint height,
                           uint stride, uint plane) {
  const uint column = get_group_id(0) * 8 + get_sub_group_local_id(), row = get_group_id(1), c = get_group_id(2);
  if (column >= width) return;
  const float v = latent[((size_t)c * height + row) * width + column] * deviation[c] + mean[c];
  vstore_half_rte(v, ((c / 16) * (size_t)plane + (size_t)(row + 1) * stride + column + 1) * 16 + c % 16, y);
}

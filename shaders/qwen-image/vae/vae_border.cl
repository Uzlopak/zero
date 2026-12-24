// ze-options:
// Zeroes the border of a blocked FP16 convolution input (vae_planes.hpp), whose buffer may hold an earlier
// tensor's values: the rows above and below the image and the columns left and right of it. Columns further
// right are read only by pixels that are not stored. Grid (ceil(max(width + 2, height) / 8), groups): lane i
// clears pixel i of both rows and of both columns. Stateful addressing.
#pragma OPENCL EXTENSION cl_khr_fp16 : enable
#pragma OPENCL EXTENSION cl_intel_subgroups : enable
__attribute__((intel_reqd_sub_group_size(8), reqd_work_group_size(8, 1, 1)))
kernel void vae_border(global half* restrict y, uint width, uint height, uint stride, uint plane) {
  const uint i = get_group_id(0) * 8 + get_sub_group_local_id(), g = get_group_id(1);
  const uint across = width + 2;
  const size_t base = (size_t)g * plane;
  const half16 zero = (half16)(0.0f);
  if (i < across) {
    vstore16(zero, 0, y + (base + i) * 16);
    vstore16(zero, 0, y + (base + (size_t)(height + 1) * stride + i) * 16);
  }
  if (i < height) {
    vstore16(zero, 0, y + (base + (size_t)(i + 1) * stride) * 16);
    vstore16(zero, 0, y + (base + (size_t)(i + 1) * stride + width + 1) * 16);
  }
}

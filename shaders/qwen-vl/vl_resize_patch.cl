#pragma OPENCL EXTENSION cl_khr_fp16 : enable
#pragma OPENCL FP_CONTRACT OFF

// Write consecutive FP16 elements of one channel plane per SIMD8 subgroup.
// The preceding axis, when present, has already rounded its result to bytes.
__attribute__((intel_reqd_sub_group_size(8), reqd_work_group_size(128, 1, 1)))
kernel void vl_resize_patch(global const uchar* src, global half* dst,
                          global const int* bounds, global const int* weights,
                          uint in_w, uint in_h, uint out_w, uint out_h,
                          uint src_stride, uint channels, uint coefficient_stride, uint vertical) {
  const uint i = get_global_id(0);
  const uint patch = i / 768, cell = patch / 4, columns = out_w / 32;
  const uint c = (i / 256) % 3;
  const uint x = (cell % columns)*32 + (patch & 1)*16 + (i & 15);
  const uint y = (cell / columns)*32 + (patch & 2)*8 + ((i >> 4) & 15);
  const uint axis = vertical ? y : x;
  const uint size = vertical ? in_h : in_w;
  const int first = clamp(bounds[2 * axis], 0, (int) size);
  const int count = clamp(bounds[2 * axis + 1], 0, (int) min(coefficient_stride, size - first));
  global const int* k = weights + axis * coefficient_stride;
  int sum = 1 << 21;
  for (int j = 0; j < count; ++j) {
    const uint offset = vertical ? (first + j) * src_stride + x * channels + c
                                 : y * src_stride + (first + j) * channels + c;
    sum += src[offset] * k[j];
  }
  const uchar sample = convert_uchar_sat(sum >> 22);
  dst[i] = convert_half_rte(((float)sample / 255.0f - 0.5f) / 0.5f);
}

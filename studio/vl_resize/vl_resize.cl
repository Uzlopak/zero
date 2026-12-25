// One lane computes one output RGB byte. Bounds are source coordinates and
// tap counts; coefficients are signed 22-bit fixed-point values.
__attribute__((intel_reqd_sub_group_size(8), reqd_work_group_size(128, 1, 1)))
kernel void vl_resize(global const uchar* src, global uchar* dst,
                          global const int* bounds, global const int* weights,
                          uint in_w, uint in_h, uint out_w, uint out_h,
                          uint src_stride, uint channels, uint coefficient_stride, uint vertical) {
  const uint i = get_global_id(0);
  const uint total = out_w * out_h * 3;
  if (i >= total) return;
  const uint c = i % 3, x = (i / 3) % out_w, y = i / (out_w * 3);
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
  dst[i] = convert_uchar_sat(sum >> 22);
}

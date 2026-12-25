// ze-options:
// 2048-column router for 256 experts, with the shared gate
// in a separate buffer. Both matrices store only the high words of FP32
// when all low words are zero. Launch 17 groups of 128 work-items per token.
#pragma OPENCL EXTENSION cl_intel_subgroups : enable
__attribute__((intel_reqd_sub_group_size(8), reqd_work_group_size(128, 1, 1)))
kernel void moe_router_decode(global const float* x, global const ushort* router,
                              global const ushort* gate, global float* y, global float* gate_sum) {
  const uint row = get_group_id(0) * 16 + get_sub_group_id();
  const uint token = get_group_id(1);
  x += token * 2048;
  if (row > 256) return;
  const uint lane = get_sub_group_local_id();
  global const ushort* w = row == 256 ? gate : router + row * 2048;
  // Preserve the two halves of the logical SIMD16 reduction in moe_router_block.
  float lo = 0.f, hi = 0.f;
  for (uint col = lane; col < 2048; col += 16) {
    lo = fma(as_float((uint)w[col] << 16), x[col], lo);
    hi = fma(as_float((uint)w[col + 8] << 16), x[col + 8], hi);
  }
  float sum = lo + hi;
  sum += intel_sub_group_shuffle(sum, lane ^ 4);
  sum += intel_sub_group_shuffle(sum, lane ^ 2);
  sum += intel_sub_group_shuffle(sum, lane ^ 1);
  if (!lane) {
    if (row == 256) gate_sum[token * 16] = sum;
    else y[token * 256 + row] = sum;
  }
}

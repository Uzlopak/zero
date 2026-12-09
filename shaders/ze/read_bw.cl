// ze-options:
// Streaming read benchmark (not part of the model): each work-item sums one float4 per iteration of a grid-stride
// loop over the buffer and writes one float, so the memory system, not arithmetic, is the limit. Enough groups keep
// enough reads in flight; the loop is deliberately simple, as the yardstick other kernels are compared with.
__attribute__((intel_reqd_sub_group_size(16), reqd_work_group_size(128, 1, 1)))
kernel void read_bw(global const float4* data, global float* out, uint count) {
  float4 sum = (float4)(0.0f);
  for (uint i = get_global_id(0); i < count; i += get_global_size(0)) sum += data[i];
  if (sum.x + sum.y + sum.z + sum.w == 123456.0f) out[get_global_id(0)] = sum.x;
}

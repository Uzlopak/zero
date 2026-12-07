// y[row] = dot(w[row], x) for an FP32 matrix: the expert router and the shared expert's gate.
// One subgroup of 16 takes two rows and shares each block of x between them. k is a multiple of 16.
#define R 2
__attribute__((intel_reqd_sub_group_size(16), reqd_work_group_size(128, 1, 1)))
kernel void moe_router_block(global const float* x, global const float* w, global float* y, uint k, uint n) {
  const uint first = (get_group_id(0) * 8 + get_sub_group_id()) * R, lane = get_sub_group_local_id();
  if (first >= n) return;
  global const uint* rows[R];
  float sum[R];
  #pragma unroll
  for (uint r = 0; r < R; ++r) {
    rows[r] = (global const uint*)w + (size_t)min(first + r, n - 1) * k;
    sum[r] = 0.0f;
  }
  #pragma nounroll
  for (uint i = 0; i < k; i += 16) {
    const float a = as_float(intel_sub_group_block_read((global const uint*)x + i));
    #pragma unroll
    for (uint r = 0; r < R; ++r) sum[r] = fma(as_float(intel_sub_group_block_read(rows[r] + i)), a, sum[r]);
  }
  #pragma unroll
  for (uint r = 0; r < R; ++r) {
    const float total = sub_group_reduce_add(sum[r]);
    if (lane == 0 && first + r < n) y[first + r] = total;
  }
}

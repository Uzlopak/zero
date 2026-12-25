// ze-options:
// Stateful addressing: x, w and y are each under 4 GB.
// y[row] = dot(w[row], x) for an FP32 matrix: the expert router and the shared expert's gate.
// One subgroup of 16 takes two rows and shares each block of x between them. k is a multiple of 16.
// Each lane sums its values i = lane, lane + 16, ... in order (moe_router_batch matches it bit for
// bit); the main loop reads eight of them per row at once, so the loads overlap.
#pragma OPENCL EXTENSION cl_intel_subgroups : enable
#define R 2
__attribute__((intel_reqd_sub_group_size(16), reqd_work_group_size(128, 1, 1)))
kernel void moe_router_block(global const float* restrict x, global const float* restrict w, global float* restrict y, uint k, uint n) {
  // The host sets bit 31 only for whole 128-column tiles with all FP32 low words zero.
  const uint high = n >> 31;
  n &= 0x7fffffffu;
  const uint first = (get_group_id(0) * 8 + get_sub_group_id()) * R, lane = get_sub_group_local_id();
  if (first >= n) return;
  // Element offsets (32-bit, so the loads use the stateful 32-bit addressing): row r at rows[r], x at at.
  global const uint* values = (global const uint*)x;
  global const uint* weights = (global const uint*)w;
  uint at = 0;
  uint rows[R];
  float sum[R];
  #pragma unroll
  for (uint r = 0; r < R; ++r) {
    rows[r] = min(first + r, n - 1) * k;
    sum[r] = 0.0f;
  }
  uint i = 0;
  #pragma nounroll
  for (; i + 128 <= k; i += 128) {
    const float8 a = as_float8(intel_sub_group_block_read8(values + at));
    float8 b[R];
    #pragma unroll
    for (uint r = 0; r < R; ++r) {
      if (high) {
        global const ushort* words = (global const ushort*)w + rows[r] + lane;
        for (uint j = 0; j < 8; ++j) b[r][j] = as_float((uint)words[16*j] << 16);
      } else {
        b[r] = as_float8(intel_sub_group_block_read8(weights + rows[r]));
      }
      rows[r] += 128;
    }
    #pragma unroll
    for (uint j = 0; j < 8; ++j)
      #pragma unroll
      for (uint r = 0; r < R; ++r) sum[r] = fma(b[r][j], a[j], sum[r]);
    at += 128;
  }
  #pragma nounroll
  for (; i < k; i += 16) {
    const float a = as_float(intel_sub_group_block_read(values + at));
    #pragma unroll
    for (uint r = 0; r < R; ++r) {
      sum[r] = fma(as_float(intel_sub_group_block_read(weights + rows[r])), a, sum[r]);
      rows[r] += 16;
    }
    at += 16;
  }
  #pragma unroll
  for (uint r = 0; r < R; ++r) {
    const float total = sub_group_reduce_add(sum[r]);
    if (lane == 0 && first + r < n) y[first + r] = total;
  }
}

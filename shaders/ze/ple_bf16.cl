// y[row] = dot(w[row], x) for a BF16 matrix (the engram key and value projections).
// One subgroup of 16 takes four rows and shares each block of x among them; eight subgroups,
// 32 rows per group of 128. k is a multiple of 16.
#pragma OPENCL EXTENSION cl_intel_subgroups_short : enable
__attribute__((intel_reqd_sub_group_size(16), reqd_work_group_size(128, 1, 1)))
kernel void ple_bf16(global const float* restrict x, global const ushort* restrict w, global float* restrict y, uint k, uint n) {
  const uint first = (get_group_id(0) * 8 + get_sub_group_id()) * 4, lane = get_sub_group_local_id();
  if (first >= n) return;
  global const ushort* row0 = w + (size_t)min(first + 0, n - 1) * k;
  global const ushort* row1 = w + (size_t)min(first + 1, n - 1) * k;
  global const ushort* row2 = w + (size_t)min(first + 2, n - 1) * k;
  global const ushort* row3 = w + (size_t)min(first + 3, n - 1) * k;
  float sum0 = 0.0f, sum1 = 0.0f, sum2 = 0.0f, sum3 = 0.0f;
  #pragma nounroll
  for (uint i = 0; i < k; i += 16) {
    const float a = as_float(intel_sub_group_block_read((global const uint*)(x + i)));
    const ushort w0 = intel_sub_group_block_read_us(row0), w1 = intel_sub_group_block_read_us(row1);
    const ushort w2 = intel_sub_group_block_read_us(row2), w3 = intel_sub_group_block_read_us(row3);
    sum0 = fma(as_float((uint)w0 << 16), a, sum0);
    sum1 = fma(as_float((uint)w1 << 16), a, sum1);
    sum2 = fma(as_float((uint)w2 << 16), a, sum2);
    sum3 = fma(as_float((uint)w3 << 16), a, sum3);
    row0 += 16; row1 += 16; row2 += 16; row3 += 16;
  }
  const float t0 = sub_group_reduce_add(sum0), t1 = sub_group_reduce_add(sum1);
  const float t2 = sub_group_reduce_add(sum2), t3 = sub_group_reduce_add(sum3);
  if (lane == 0) {
    if (first + 0 < n) y[first + 0] = t0;
    if (first + 1 < n) y[first + 1] = t1;
    if (first + 2 < n) y[first + 2] = t2;
    if (first + 3 < n) y[first + 3] = t3;
  }
}

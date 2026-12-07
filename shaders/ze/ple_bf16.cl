// y[row] = dot(w[row], x) for a BF16 matrix (the engram key and value projections).
// One subgroup of 16 per row, eight rows per group of 128. k is a multiple of 16.
__attribute__((intel_reqd_sub_group_size(16), reqd_work_group_size(128, 1, 1)))
kernel void ple_bf16(global const float* x, global const ushort* w, global float* y, uint k, uint n) {
  const uint row = get_group_id(0) * 8 + get_sub_group_id(), lane = get_sub_group_local_id();
  if (row >= n) return;
  float sum = 0.0f;
  #pragma nounroll
  for (uint i = lane; i < k; i += 16) sum = fma(as_float((uint)w[(size_t)row * k + i] << 16), x[i], sum);
  const float total = sub_group_reduce_add(sum);
  if (lane == 0) y[row] = total;
}

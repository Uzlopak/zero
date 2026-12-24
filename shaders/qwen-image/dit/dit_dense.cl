// ze-options:
// y[token][row] = W[row] . x[token] in FP32, for the DiT's small projections. W is stored in tiles of eight rows,
// dword c * 8 + l = column c of row l, so a block read gives eight columns of the lanes' rows. n is a multiple
// of 8. Grid (ceil(m / 4), n / 8), one subgroup of 8: lane = row, four tokens. Stateful addressing.
#pragma OPENCL EXTENSION cl_intel_subgroups : enable
__attribute__((intel_reqd_sub_group_size(8), reqd_work_group_size(8, 1, 1)))
kernel void dit_dense(global const float* restrict x, global const uint* restrict weights, global float* restrict y,
                      uint m, uint k, uint n) {
  const uint token = get_group_id(0) * 4, row = get_group_id(1) * 8, lane = get_sub_group_local_id();
  global const uint* w = weights + (size_t)row * k;
  float4 sum = (float4)(0.0f);
  for (uint c = 0; c < k; ++c) {
    const float weight = as_float(intel_sub_group_block_read(w + (size_t)c * 8));
    const float4 value = (float4)(x[(size_t)token * k + c], x[(size_t)min(token + 1, m - 1) * k + c],
                                  x[(size_t)min(token + 2, m - 1) * k + c], x[(size_t)min(token + 3, m - 1) * k + c]);
    sum = fma((float4)(weight), value, sum);
  }
  float values[4];
  vstore4(sum, 0, values);
  for (uint t = 0; t < 4; ++t)
    if (token + t < m) intel_sub_group_block_write((global uint*)(y + (size_t)(token + t) * n + row), as_uint(values[t]));
}

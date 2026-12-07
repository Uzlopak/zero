// residual[s][i] += block[i] * 2 * sigmoid(inject[s]). Grid: one item per residual value.
__attribute__((intel_reqd_sub_group_size(16), reqd_work_group_size(128, 1, 1)))
kernel void hc_combine(global float* residual, global const float* block, global const float* inject, uint width,
                       uint streams) {
  const uint at = get_global_id(0), s = at / width;
  residual[at] += block[at - s * width] * (2.0f / (1.0f + exp(-inject[s])));
}

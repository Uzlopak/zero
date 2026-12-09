// residual[t][s][c] += block[t][c] * 2 * sigmoid(inject[t * stride + s]). Grid (width / 128, tokens * streams):
// x is the channel, group y the row t * streams + s, so (t, s) is one division per group, uniform.
__attribute__((intel_reqd_sub_group_size(16), reqd_work_group_size(128, 1, 1)))
kernel void hc_combine(global float* residual, global const float* block, global const float* inject, uint width,
                       uint streams, uint stride) {
  const uint c = get_global_id(0), row = get_group_id(1), token = row / streams, s = row - token * streams;
  residual[row * width + c] += block[token * width + c] * (2.0f / (1.0f + exp(-inject[token * stride + s])));
}

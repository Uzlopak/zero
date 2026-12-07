// residual[t][s][c] += block[t][c] * 2 * sigmoid(inject[t * stride + s]). Grid: one item per residual
// value, token after token.
__attribute__((intel_reqd_sub_group_size(16), reqd_work_group_size(128, 1, 1)))
kernel void hc_combine(global float* residual, global const float* block, global const float* inject, uint width,
                       uint streams, uint stride) {
  const uint at = get_global_id(0), token = at / (width * streams), rest = at - token * width * streams;
  const uint s = rest / width;
  residual[at] += block[token * width + rest - s * width] * (2.0f / (1.0f + exp(-inject[token * stride + s])));
}

// mixed[t][c] = mean over streams of normed[t][s][c] * sigmoid(gate[t][s][c]). Grid: one item per mixed
// value, token after token.
__attribute__((intel_reqd_sub_group_size(16), reqd_work_group_size(128, 1, 1)))
kernel void hc_mix(global const float* normed, global const float* gate, global float* mixed, uint width,
                   uint streams) {
  const uint i = get_global_id(0), token = i / width, c = i - token * width, base = token * streams * width + c;
  float sum = 0.0f;
  #pragma nounroll
  for (uint s = 0; s < streams; ++s) sum += normed[base + s * width] / (1.0f + exp(-gate[base + s * width]));
  mixed[i] = sum / (float)streams;
}

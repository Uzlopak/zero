// mixed[i] = mean over streams of normed[s][i] * sigmoid(gate[s][i]).
__attribute__((intel_reqd_sub_group_size(16), reqd_work_group_size(128, 1, 1)))
kernel void hc_mix(global const float* normed, global const float* gate, global float* mixed, uint width,
                   uint streams) {
  const uint i = get_global_id(0);
  float sum = 0.0f;
  #pragma nounroll
  for (uint s = 0; s < streams; ++s) sum += normed[s * width + i] / (1.0f + exp(-gate[s * width + i]));
  mixed[i] = sum / (float)streams;
}

// Qwen4 per-stream RMS norm: one group of 128 per stream.
// y[s][i] = x[s][i] * rsqrt(sum(x[s]^2) / width + epsilon) * w[s][i]. width is a multiple of 128.
__attribute__((intel_reqd_sub_group_size(16), reqd_work_group_size(128, 1, 1)))
kernel void hc_norm(global const float* x, global const float* w, global float* y, uint width, float epsilon, uint streams) {
  // Groups past `streams` are later tokens: the same weights again.
  const uint base = get_group_id(0) * width, lane = get_local_id(0);
  global const float* wr = w + (get_group_id(0) % streams) * width - base;
  float square = 0.0f;
  #pragma nounroll
  for (uint i = lane; i < width; i += 128) square += x[base + i] * x[base + i];
  local float partial[8];
  const float sum = sub_group_reduce_add(square);
  if (get_sub_group_local_id() == 0) partial[get_sub_group_id()] = sum;
  barrier(CLK_LOCAL_MEM_FENCE);
  float total = 0.0f;
  for (uint s = 0; s < get_num_sub_groups(); ++s) total += partial[s];
  const float scale = native_rsqrt(total / (float)width + epsilon);
  #pragma nounroll
  for (uint i = lane; i < width; i += 128) y[base + i] = x[base + i] * scale * wr[base + i];
}

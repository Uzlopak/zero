// Qwen4 per-stream RMS norm: one group of 128 per stream.
// y[s][i] = x[s][i] * rsqrt(sum(x[s]^2) / width + epsilon) * w[s][i]. width is a multiple of 128.
// Each work-item sums its values i = lane, lane + 128, ... in order; the loops load 16 of them at
// once, so the loads overlap instead of waiting for each other.
__attribute__((intel_reqd_sub_group_size(16), reqd_work_group_size(128, 1, 1)))
kernel void hc_norm(global const float* x, global const float* w, global float* y, uint width, float epsilon, uint streams) {
  // Groups past `streams` are later tokens: the same weights again.
  const uint base = get_group_id(0) * width, lane = get_local_id(0);
  global const float* wr = w + (get_group_id(0) % streams) * width - base;
  float square = 0.0f;
  uint i = lane;
  #pragma nounroll
  for (; i + 15 * 128 < width; i += 16 * 128) {
    float v[16];
    #pragma unroll
    for (uint j = 0; j < 16; ++j) v[j] = x[base + i + j * 128];
    #pragma unroll
    for (uint j = 0; j < 16; ++j) square += v[j] * v[j];
  }
  #pragma nounroll
  for (; i < width; i += 128) square += x[base + i] * x[base + i];
  local float partial[8];
  const float sum = sub_group_reduce_add(square);
  if (get_sub_group_local_id() == 0) partial[get_sub_group_id()] = sum;
  barrier(CLK_LOCAL_MEM_FENCE);
  float total = 0.0f;
  // 128 work-items are 8 subgroups of 16: a constant count, unrolled, reads the partials in one SLM block and adds
  // them in the same order.
  #pragma unroll
  for (uint s = 0; s < 8; ++s) total += partial[s];
  const float scale = native_rsqrt(total / (float)width + epsilon);
  i = lane;
  #pragma nounroll
  for (; i + 15 * 128 < width; i += 16 * 128) {
    float v[16], g[16];
    #pragma unroll
    for (uint j = 0; j < 16; ++j) {
      v[j] = x[base + i + j * 128];
      g[j] = wr[base + i + j * 128];
    }
    #pragma unroll
    for (uint j = 0; j < 16; ++j) y[base + i + j * 128] = v[j] * scale * g[j];
  }
  #pragma nounroll
  for (; i < width; i += 128) y[base + i] = x[base + i] * scale * wr[base + i];
}

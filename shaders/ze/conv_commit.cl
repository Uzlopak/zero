// Applies the first step.tokens inputs of a deferred conv run to the history [channel][3]
// (port of shaders/qwen35_conv_commit.comp). One work-item per channel; `channels` = heads * 128.
__attribute__((intel_reqd_sub_group_size(16), reqd_work_group_size(128, 1, 1)))
kernel void conv_commit(global const float* x, global float* history, global const uint* step, uint channels) {
  const uint c = get_global_id(0);
  if (c >= channels) return;
  float3 past = (float3)(history[3 * c], history[3 * c + 1], history[3 * c + 2]);
  #pragma nounroll
  for (uint t = 0; t < step[1]; ++t) past = (float3)(past.y, past.z, x[t * channels + c]);
  history[3 * c] = past.x; history[3 * c + 1] = past.y; history[3 * c + 2] = past.z;
}

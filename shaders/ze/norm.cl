// RMSNorm (port of shaders/qwen35_norm.comp): one 128-work-item group per token.
// flags bit 0: h += delta first (written back); bit 2: every group reads the last live row.
// y = h * rsqrt(sum(h^2) / width + epsilon) * w. The sum is reduced as Vulkan does at logical
// subgroup 16: per-lane partial sums, a subgroup add, then the eight subgroup sums added in order.
// step = {position, tokens, epsilon, rope_base}.
__attribute__((intel_reqd_sub_group_size(16), reqd_work_group_size(128, 1, 1)))
kernel void norm(global const float* delta, global const float* w, global float* y, global float* h,
                 global const uint* step, uint width, uint flags) {
  const uint tokens = step[1];
  const uint group = get_group_id(0);
  if (group >= tokens) return;
  const float epsilon = as_float(step[2]);
  const bool add = (flags & 1) != 0, last = (flags & 4) != 0;
  const uint base = (last ? tokens - 1 : group) * width, lane = get_local_id(0), target = group * width;
  local float partial[8];
  float square = 0.0f;
  #pragma nounroll
  for (uint i = lane; i < width; i += 128) {
    float value = h[base + i];
    if (add) { value += delta[base + i]; h[base + i] = value; }
    square += value * value;
  }
  const float sum = sub_group_reduce_add(square);
  if (get_sub_group_local_id() == 0) partial[get_sub_group_id()] = sum;
  barrier(CLK_LOCAL_MEM_FENCE);
  float total = 0.0f;
  for (uint s = 0; s < get_num_sub_groups(); ++s) total += partial[s];
  const float scale = native_rsqrt(total * native_recip((float)width) + epsilon);
  #pragma nounroll
  for (uint i = lane; i < width; i += 128) y[target + i] = h[base + i] * scale * w[i];
}

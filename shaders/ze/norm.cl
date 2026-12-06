// ze-options:
// Stateful addressing: every buffer this kernel touches is under 4 GB, and 32-bit surface offsets make its loads cheaper.
// RMSNorm (port of shaders/qwen35_norm.comp): one 128-work-item group per token.
// flags bit 0: h += delta first (written back); bit 2: every group reads the last live row.
// y = h * rsqrt(sum(h^2) / width + epsilon) * w. The sum is reduced as Vulkan does at logical
// subgroup 16 (see sum16), then the eight subgroup sums in order; width is a power of two so total/width is exact.
// step = {position, tokens, epsilon, rope_base}.
// Sum of a value over the 16 lanes in the order Vulkan's subgroupAdd uses at subgroup 16 (the inclusive scan
// Mesa emits, read at lane 15): ((a0+a1)+(a2+a3)) + ((a4+a5)+(a6+a7)), plus ((a8+a9)+(a10+a11)) + ((a12+a13)+(a14+a15)).
float sum16(float v) {
  float a[16];
  for (uint l = 0; l < 16; ++l) a[l] = intel_sub_group_shuffle(v, l);
  const float low = ((a[0] + a[1]) + (a[2] + a[3])) + ((a[4] + a[5]) + (a[6] + a[7]));
  return low + (((a[8] + a[9]) + (a[10] + a[11])) + ((a[12] + a[13]) + (a[14] + a[15])));
}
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
  const float sum = sum16(square);
  if (get_sub_group_local_id() == 0) partial[get_sub_group_id()] = sum;
  barrier(CLK_LOCAL_MEM_FENCE);
  float total = 0.0f;
  for (uint s = 0; s < get_num_sub_groups(); ++s) total += partial[s];
  const float scale = native_rsqrt(total * native_recip((float)width) + epsilon);
  #pragma nounroll
  for (uint i = lane; i < width; i += 128) y[target + i] = h[base + i] * scale * w[i];
}

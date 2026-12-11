// DFlash 2's per-head q/k norm and neox rotation, in place: x[t][h][0..128) = rope(rmsnorm(x) * weight) at position
// position[0] + t, element d paired with d +- 64, frequency rope_base^(-2 pair / 128). Grid (heads, rows), 128 items:
// one head of one row per group, item d the element.
__attribute__((intel_reqd_sub_group_size(8), reqd_work_group_size(128, 1, 1)))
kernel void dflash2_heads_ze(global float* x, global const float* weight, global const uint* position, uint heads,
                             float epsilon, float rope_base) {
  const uint d = get_local_id(0), h = get_group_id(0), t = get_group_id(1);
  global float* head = x + ((ulong)t * heads + h) * 128;
  local float shared[128];
  const float value = head[d];
  shared[d] = value * value;
  barrier(CLK_LOCAL_MEM_FENCE);
  for (uint stride = 64; stride > 0; stride >>= 1) {
    if (d < stride) shared[d] += shared[d + stride];
    barrier(CLK_LOCAL_MEM_FENCE);
  }
  const float normed = value * (1.0f / sqrt(shared[0] / 128.0f + epsilon)) * weight[d];
  barrier(CLK_LOCAL_MEM_FENCE);
  shared[d] = normed;
  barrier(CLK_LOCAL_MEM_FENCE);
  const uint pair = d & 63;
  const float angle = (float)(position[0] + t) * native_exp2((-2.0f * (float)pair / 128.0f) * native_log2(rope_base));
  const float partner = shared[d ^ 64];
  head[d] = normed * native_cos(angle) + (d < 64 ? -partner : partner) * native_sin(angle);
}

// Per head of 128 channels: y = RMSNorm(o) * w * SiLU(z) (port of shaders/qwen35_gdn_out.comp); grid (heads, tokens),
// 128 work-items per group, logical subgroup 16. The lane sum uses sum16 (Vulkan subgroupAdd order); total/128 + epsilon is
// one mad with 1/128 and SiLU is z * rcp(1 + exp2(z * -log2 e)), as Vulkan lowers them. step = {position, tokens, epsilon, rope_base}.
// Sum of a value over the 16 lanes in the order Vulkan's subgroupAdd uses at subgroup 16 (the inclusive scan
// Mesa emits, read at lane 15): ((a0+a1)+(a2+a3)) + ((a4+a5)+(a6+a7)), plus ((a8+a9)+(a10+a11)) + ((a12+a13)+(a14+a15)).
float sum16(float v) {
  float a[16];
  for (uint l = 0; l < 16; ++l) a[l] = intel_sub_group_shuffle(v, l);
  const float low = ((a[0] + a[1]) + (a[2] + a[3])) + ((a[4] + a[5]) + (a[6] + a[7]));
  return low + (((a[8] + a[9]) + (a[10] + a[11])) + ((a[12] + a[13]) + (a[14] + a[15])));
}
__attribute__((intel_reqd_sub_group_size(16), reqd_work_group_size(128, 1, 1)))
kernel void gdn_out(global const float* x, global const float* w, global const float* z, global float* y,
                    global const uint* step, uint heads) {
  if (get_group_id(1) >= step[1]) return;
  const float epsilon = as_float(step[2]);
  const uint lane = get_local_id(0), at = (get_group_id(1) * heads + get_group_id(0)) * 128 + lane;
  local float partial[8];
  const float value = x[at];
  // z and w do not depend on the norm: loaded before the barrier, their latency overlaps the reduction.
  const float zz = z[at], weight = w[lane];
  const float sum = sum16(value * value);
  if (get_sub_group_local_id() == 0) partial[get_sub_group_id()] = sum;
  barrier(CLK_LOCAL_MEM_FENCE);
  float total = 0.0f;
  // 128 work-items are 8 subgroups of 16: a constant count, unrolled, reads the partials in one SLM block and adds
  // them in the same order.
  #pragma unroll
  for (uint s = 0; s < 8; ++s) total += partial[s];
  const float gate = zz * native_recip(1.0f + native_exp2(zz * -1.44269504f));
  y[at] = value * native_rsqrt(total * 0.0078125f + epsilon) * weight * gate;
}

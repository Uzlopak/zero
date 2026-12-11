// ze-options:
// Qwen4's delta-net output: y = RMSNorm(o) * w * sigmoid(z) per head of 128 channels.
// gdn_out with a sigmoid gate in place of SiLU; grid ((heads + 15) / 16, tokens), 128 work-items per group.
// Native SIMD8: subgroup s owns head 16 * group + s whole, so the sum of squares needs no SLM or barrier.
// Block reads give lane l the channels l + 8p (p = 0..15): register p holds channels 8p..8p+7, one per lane.
// The sum of squares keeps the order of the SIMD16 version (Vulkan's subgroupAdd at 16 per group of 16
// channels, ((a0+a1)+(a2+a3))+((a4+a5)+(a6+a7)) plus the same over a8..a15, then the eight group sums in
// order), written out explicitly per register.
#pragma OPENCL EXTENSION cl_intel_subgroups : enable
// The tree sum of the 16 channels held by two registers, eight lanes each: every lane read by a constant index
// and added as written (an xor butterfly would let the compiler substitute its own reduction order).
float tree8(float v) {
  float a[8];
  for (uint l = 0; l < 8; ++l) a[l] = sub_group_broadcast(v, l);
  return ((a[0] + a[1]) + (a[2] + a[3])) + ((a[4] + a[5]) + (a[6] + a[7]));
}
float sum16(float low, float high) { return tree8(low) + tree8(high); }
__attribute__((intel_reqd_sub_group_size(8), reqd_work_group_size(128, 1, 1)))
kernel void gdn_out_sigmoid(global const float* x, global const float* w, global const float* z, global float* y,
                            global const uint* step, uint heads) {
  const uint token = get_group_id(1), head = get_group_id(0) * 16 + get_sub_group_id();
  if (token >= step[1] || head >= heads) return;
  const float epsilon = as_float(step[2]);
  const size_t at = ((size_t)token * heads + head) * 128;
  global const uint* xp = (global const uint*)(x + at);
  global const uint* zp = (global const uint*)(z + at);
  const float8 x0 = as_float8(intel_sub_group_block_read8(xp)), x1 = as_float8(intel_sub_group_block_read8(xp + 64));
  const float8 z0 = as_float8(intel_sub_group_block_read8(zp)), z1 = as_float8(intel_sub_group_block_read8(zp + 64));
  const float8 w0 = as_float8(intel_sub_group_block_read8((global const uint*)w));
  const float8 w1 = as_float8(intel_sub_group_block_read8((global const uint*)w + 64));
  const float8 q0 = x0 * x0, q1 = x1 * x1;
  float total = 0.0f;
  total += sum16(q0.s0, q0.s1);
  total += sum16(q0.s2, q0.s3);
  total += sum16(q0.s4, q0.s5);
  total += sum16(q0.s6, q0.s7);
  total += sum16(q1.s0, q1.s1);
  total += sum16(q1.s2, q1.s3);
  total += sum16(q1.s4, q1.s5);
  total += sum16(q1.s6, q1.s7);
  const float scale = native_rsqrt(total * 0.0078125f + epsilon);
  const float8 g0 = native_recip(1.0f + native_exp2(z0 * -1.44269504f));
  const float8 g1 = native_recip(1.0f + native_exp2(z1 * -1.44269504f));
  global uint* yp = (global uint*)(y + at);
  intel_sub_group_block_write8(yp, as_uint8(x0 * scale * w0 * g0));
  intel_sub_group_block_write8(yp + 64, as_uint8(x1 * scale * w1 * g1));
}

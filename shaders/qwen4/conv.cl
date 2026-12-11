// Depthwise causal conv + SiLU (port of shaders/qwen35_conv.comp): one 128-work-item group per head of 128
// channels; tokens run in order and update the history [channel][3]. The first `extra` heads (GDN Q and K) are
// also L2 normalized. flags bit 1 defers the history write (qwen35_conv_commit publishes it).
// SiLU is lowered as Vulkan does: x * rcp(1 + exp2(-x * log2 e)). step = {position, tokens, epsilon, rope_base}.
// Sum of a value over the 16 lanes in the order Vulkan's subgroupAdd uses at subgroup 16 (the inclusive scan
// Mesa emits, read at lane 15): ((a0+a1)+(a2+a3)) + ((a4+a5)+(a6+a7)), plus ((a8+a9)+(a10+a11)) + ((a12+a13)+(a14+a15)).
float sum16(float v) {
  float a[16];
  for (uint l = 0; l < 16; ++l) a[l] = intel_sub_group_shuffle(v, l);
  const float low = ((a[0] + a[1]) + (a[2] + a[3])) + ((a[4] + a[5]) + (a[6] + a[7]));
  return low + (((a[8] + a[9]) + (a[10] + a[11])) + ((a[12] + a[13]) + (a[14] + a[15])));
}
__attribute__((intel_reqd_sub_group_size(16), reqd_work_group_size(128, 1, 1)))
kernel void conv(global const float* x, global const float* w, global float* y, global float* history,
                 global const uint* step, uint heads, uint extra, uint flags) {
  const uint head = get_group_id(0), c = head * 128 + get_local_id(0), tokens = step[1];
  const float epsilon = as_float(step[2]);
  // Subgroup sums of the L2 norm, double-buffered by token: token t writes partial[t & 1] while a slower
  // subgroup may still read token t - 1's sums from the other buffer. Its own buffer was last read for token
  // t - 2, and every subgroup finished that before passing token t - 1's barrier, so one barrier per token is enough.
  local float partial[2][8];
  float3 past = (float3)(history[3 * c], history[3 * c + 1], history[3 * c + 2]);
  const float4 taps = (float4)(w[4 * c], w[4 * c + 1], w[4 * c + 2], w[4 * c + 3]);
  // Token t's channel c is at t * stride + c in x and y: the pointers step one token at a time.
  const uint stride = heads * 128;
  global const float* in = x + c;
  global float* out = y + c;
  #pragma nounroll
  for (uint t = 0; t < tokens; ++t, in += stride, out += stride) {
    const float value = *in;
    const float sum4 = dot((float4)(past, value), taps);
    float mixed = sum4 * native_recip(1.0f + native_exp2(sum4 * -1.44269504f));
    past = (float3)(past.y, past.z, value);
    if (head < extra) {
      const float sum = sum16(mixed * mixed);
      local float* sums = partial[t & 1u];
      if (get_sub_group_local_id() == 0) sums[get_sub_group_id()] = sum;
      barrier(CLK_LOCAL_MEM_FENCE);
      float total = epsilon;
      // 128 work-items are 8 subgroups of 16: a constant count, unrolled, reads the partials in one SLM block and adds
      // them in the same order.
      #pragma unroll
      for (uint s = 0; s < 8; ++s) total += sums[s];
      mixed *= native_rsqrt(total);
    }
    *out = mixed;
  }
  if (flags & 2) return;
  history[3 * c] = past.x; history[3 * c + 1] = past.y; history[3 * c + 2] = past.z;
}

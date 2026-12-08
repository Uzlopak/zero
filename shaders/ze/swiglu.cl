// y = SiLU(gate) * up over the live tokens * n values (port of shaders/qwen35_swiglu.comp), four values per
// work-item (n is a multiple of 4). SiLU is lowered the way the Vulkan compiler lowers it: exp(x) =
// exp2(x * log2(e)) on the native math unit, and x / d = x * rcp(d); per value the same expression as before.
__attribute__((intel_reqd_sub_group_size(8)))
kernel void swiglu(global const float4* gate, global const float4* up, global float4* y,
                   global const uint* step, uint n) {
  const uint live = step[1] * n / 4;
  for (uint i = get_global_id(0); i < live; i += get_global_size(0)) {
    const float4 g = gate[i];
    y[i] = (g * native_recip(1.0f + native_exp2(-g * 1.44269504f))) * up[i];
  }
}

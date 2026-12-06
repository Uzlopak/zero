// y = SiLU(gate) * up over the live tokens * n values (port of shaders/qwen35_swiglu.comp).
// SiLU is lowered the way the Vulkan compiler lowers it: exp(x) = exp2(x * log2(e)) on the
// native math unit, and x / d = x * rcp(d).
__attribute__((intel_reqd_sub_group_size(8)))
kernel void swiglu(global const float* gate, global const float* up, global float* y,
                   global const uint* step, uint n) {
  const uint live = step[1] * n;
  for (uint i = get_global_id(0); i < live; i += get_global_size(0)) {
    const float g = gate[i];
    y[i] = (g * native_recip(1.0f + native_exp2(-g * 1.44269504f))) * up[i];
  }
}

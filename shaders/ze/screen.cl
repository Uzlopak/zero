// 2-bit draft screen (port of shaders/qwen35_screen.comp): approximate logits of every output row from its 2-bit codes and the int8
// activation of q8_pack. x: K/32 block scales (float bits) then K int8 values, four per word. codes/steps: the 16-row tile layout of
// the screen pack, group (tile, block, lane) at ((tile*blocks + block)*16 + lane), 8 code bytes and an FP16 step each.
// One subgroup of 16 per tile of 16 rows (lane = row), eight tiles per workgroup of 128. Integer dots are exact, so only the float
// accumulation order (one fma per block, in block order) must match Vulkan.
#pragma OPENCL FP_CONTRACT OFF
__attribute__((intel_reqd_sub_group_size(16), reqd_work_group_size(128, 1, 1)))
kernel void screen(global const uint* x, global const uint2* codes, global const uint* steps, global float* y, uint k, uint n) {
  const uint blocks = k / 32, tile = get_group_id(0) * 8 + get_sub_group_id(), lane = get_sub_group_local_id();
  const uint row = tile * 16 + lane;
  if (row >= n) return;
  float sum = 0.0f;
  #pragma nounroll
  for (uint b = 0; b < blocks; ++b) {
    const uint at = (tile * blocks + b) * 16 + lane;
    const uint2 packed_codes = codes[at];
    const float size = vload_half2(0, (global const half*)(steps + at / 2))[at & 1];
    int dots = 0;
    #pragma unroll
    for (uint i = 0; i < 8; ++i) {
      const uint v = (i < 4 ? packed_codes.x : packed_codes.y) >> ((i % 4) * 2);
      // Codes 0..3 become bytes -3,-1,1,3 without cross-byte carries.
      const uint low = (~v >> 1) & 0x01010101u;
      const uint levels = 0x01010101u | ((v & 0x01010101u) << 1) | (low * 252u);
      const uint word = x[blocks + b * 8 + i];
      dots += (int)(char)(levels) * (int)(char)(word) + (int)(char)(levels >> 8) * (int)(char)(word >> 8) +
              (int)(char)(levels >> 16) * (int)(char)(word >> 16) + (int)(char)(levels >> 24) * (int)(char)(word >> 24);
    }
    sum = fma((float)dots, 0.5f * size * as_float(x[b]), sum);
  }
  y[row] = sum;
}

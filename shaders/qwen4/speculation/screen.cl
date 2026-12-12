// ze-options: -cl-std=CL3.0 -cl-intel-greater-than-4GB-buffer-required
// 2-bit draft screen (port of shaders/qwen35_screen.comp): approximate logits of every output row from its 2-bit codes and the int8
// activation of q8_pack. x: K/32 block scales (float bits) then K int8 values, four per word. codes/steps: the 16-row tile layout of
// the screen pack, group (tile, block, lane) at ((tile*blocks + block)*16 + lane), 8 code bytes and an FP16 step each.
// One subgroup of 16 per tile of 16 rows (lane = row), eight tiles per workgroup of 128. Integer dots are exact, so only the float
// accumulation order (one fma per block, in block order) must match Vulkan.
#pragma OPENCL FP_CONTRACT OFF
#pragma OPENCL EXTENSION cl_khr_integer_dot_product : enable
__attribute__((intel_reqd_sub_group_size(8), reqd_work_group_size(128, 1, 1)))
kernel void screen(global const uint* x, global const uint2* codes, global const uint* steps, global float* y, uint k, uint n) {
  const uint blocks = k / 32;
  const uint tile = get_group_id(0) * 8 + get_local_id(0) / 16, lane = get_local_id(0) % 16;
  const uint row = tile * 16 + lane;
  if (row >= n) return;
  // Group (tile, b, lane) at (tile * blocks + b) * 16 + lane: 16 groups a block; the block's eight activation words follow
  // the K / 32 scales.
  global const uint2* code_at = codes + (tile * blocks * 16 + lane);
  global const half* step_at = (global const half*)steps + (tile * blocks * 16 + lane);
  global const uint* scale_at = x;
  global const uint* words = x + blocks;
  float sum = 0.0f;
  #pragma nounroll
  for (uint b = 0; b < blocks; ++b, code_at += 16, step_at += 16, ++scale_at, words += 8) {
    const uint2 packed_codes = *code_at;
    const float size = vload_half(0, step_at);
    const uint8 word = vload8(0, words);
    int dots = 0;
    #pragma unroll
    for (uint i = 0; i < 8; ++i) {
      const uint v = (i < 4 ? packed_codes.x : packed_codes.y) >> ((i % 4) * 2);
      // Codes 0..3 become bytes -3,-1,1,3 without cross-byte carries.
      const uint low = (~v >> 1) & 0x01010101u;
      const uint levels = 0x01010101u | ((v & 0x01010101u) << 1) | (low * 252u);
      // Four signed byte products, exact in int.
      dots += dot(as_char4(levels), as_char4(((const uint*)&word)[i]));
    }
    sum = fma((float)dots, 0.5f * size * as_float(*scale_at), sum);
  }
  y[row] = sum;
}

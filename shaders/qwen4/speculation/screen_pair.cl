// ze-options: -cl-std=CL3.0 -cl-intel-greater-than-4GB-buffer-required
// 2-bit draft screen: approximate logits of every output row from its 2-bit codes and the int8
// activation of screen_pack. x: K/32 block scales (float bits) then K int8 values in transposed 4x4 tiles. codes/steps: the 16-row tile layout of
// the screen pack, group (tile, block, lane) at ((tile*blocks + block)*16 + lane), 8 code bytes and an FP16 step each.
// Two SIMD8 subgroups per tile of 16 rows (lane = row), eight tiles per workgroup of 128. Integer dots are exact, so only the float
// accumulation order (one fma per block, in block order) must not change.
#pragma OPENCL FP_CONTRACT OFF
#pragma OPENCL EXTENSION cl_khr_integer_dot_product : enable
// best takes the highest score as key << 32 | ~row: order_key() sorts like the floats, both zeros alike, NaN and +inf on top,
// and the lowest row wins a tie. head_choice clears it before and turns it into the token after.
#pragma OPENCL EXTENSION cl_khr_int64_base_atomics : enable
#pragma OPENCL EXTENSION cl_khr_int64_extended_atomics : enable
uint order_key(float score) {
  const uint bits = as_uint(score), magnitude = bits & 0x7fffffffu;
  if (magnitude > 0x7f800000u || bits == 0x7f800000u) return 0xffffffffu;
  return (int)bits < 0 ? 0u - bits : bits | 0x80000000u;
}
void raise_best(global ulong* best, float score, uint row) {
  atom_max((volatile global ulong*)best, (ulong)order_key(score) << 32 | (uint)~row);
}
__attribute__((intel_reqd_sub_group_size(8), reqd_work_group_size(128, 1, 1)))
kernel void screen_pair(global const uint* x, global const uint2* codes, global const uint* steps, global float* y, uint k, uint n,
                        global const uint* xb, global float* yb, global const uint* gate_a,
                        global const uint* gate_b, uint gated, global ulong* best, global ulong* best_b) {
  const bool left = !gated || gate_a[0], right = !gated || gate_b[0];
  if (!left && !right) return;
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
  float sum = 0.0f, sum_b = 0.0f;
  #pragma nounroll
  for (uint b = 0; b < blocks; ++b, code_at += 16, step_at += 16, ++scale_at, words += 8) {
    const uint2 packed_codes = *code_at;
    const float size = vload_half(0, step_at);
    const uint8 word = vload8(0, words);
    const uint8 word_b = vload8(b, xb + blocks);
    int dots = 0, dots_b = 0;
    #pragma unroll
    for (uint i = 0; i < 8; ++i) {
      const uint v = (i < 4 ? packed_codes.x : packed_codes.y) >> ((i % 4) * 2);
      // 125 + 2*code fits in one byte. Flipping its sign bit yields -3, -1, 1 or 3.
      const uint levels = (((v << 1) & 0x06060606u) + 0x7d7d7d7du) ^ 0x80808080u;
      // Four signed byte products, exact in int.
      // The four columns occupy separate words. DPAS reads this layout directly.
      const char* tile = (const char*)&word + (i / 4) * 16 + i % 4;
      dots += dot(as_char4(levels), (char4)(tile[0], tile[4], tile[8], tile[12]));
      const char* t = (const char*)&word_b + (i / 4) * 16 + i % 4;
      dots_b += dot(as_char4(levels), (char4)(t[0], t[4], t[8], t[12]));
    }
    sum = fma((float)dots, 0.5f * size * as_float(*scale_at), sum);
    sum_b = fma((float)dots_b, 0.5f * size * as_float(xb[b]), sum_b);
  }
  if (left) { y[row] = sum; raise_best(best, sum, row); }
  if (right) { yb[row] = sum_b; raise_best(best_b, sum_b, row); }
}

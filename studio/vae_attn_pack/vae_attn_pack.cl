// ze-options:
// The dpas operands of the middle attention from the blocked FP32 [q, k, v] channels (groups of 16 each). A token
// is a pixel of the grid padded to tokens_wide columns, a multiple of 8; tile = 8 consecutive tokens.
// q[tile][group]: 8 tokens of 16 FP16 (the A operand). k[tile][group]: dword i * 8 + l = channels 2i, 2i + 1 of
// token l. v[key group][group][even, odd]: dword i * 8 + l = keys 2i, 2i + 1 (of the key group's 16) for channel
// 2l (even) or 2l + 1 (odd). Grid (tiles, groups). Stateful addressing.
#pragma OPENCL EXTENSION cl_khr_fp16 : enable
#pragma OPENCL EXTENSION cl_intel_subgroups : enable
#pragma OPENCL EXTENSION cl_intel_subgroups_long : enable
#define SG8 __attribute__((intel_reqd_sub_group_size(8), reqd_work_group_size(8, 1, 1)))

SG8 kernel void vae_attn_pack(global const float* restrict x, global half* restrict q, global uint* restrict k,
                              global half* restrict v, uint tokens_wide, uint stride, uint plane, uint groups) {
  const uint tile = get_group_id(0), g = get_group_id(1), lane = get_sub_group_local_id();
  const uint first = tile * 8, row = first / tokens_wide, column = first % tokens_wide;
  const size_t at = (size_t)(row + 1) * stride + column + 1;
  const size_t index = (size_t)tile * groups + g;
  vstore_half16_rte(vload16(0, x + (g * (size_t)plane + at + lane) * 16), 0, q + (index * 8 + lane) * 16);
  const float16 key = vload16(0, x + ((groups + g) * (size_t)plane + at + lane) * 16);
  intel_sub_group_block_write8(k + index * 64, as_uint8(convert_half16_rte(key)));
  // Lane l moves channels 2l and 2l + 1 of the tile's eight values: pairs 4 (tile % 2) to 4 (tile % 2) + 3.
  global half* out = v + ((size_t)(tile / 2) * groups + g) * 256;
  #pragma unroll
  for (uint p = 0; p < 8; ++p) {
    const float2 value = vload2(0, x + ((2 * groups + g) * (size_t)plane + at + p) * 16 + 2 * lane);
    const uint key_at = (tile % 2) * 8 + p;
    const uint half_at = ((key_at / 2) * 8 + lane) * 2 + key_at % 2;
    vstore_half_rte(value.x, half_at, out);
    vstore_half_rte(value.y, 128 + half_at, out);
  }
}

// The FP16 activations of every expert's list (moe_group), tiled for the matrix engine, so the expert
// products (moe_iq4xs_f16, moe_q4k_f16) load each A operand with one block read. List e begins at
// entry starts[e]; it is cut into tiles of 8 entries, the last tile filled by repeating the list's last
// entry. A tile holds per step of 32 values two A operands, low then high: dword i * 8 + l of the low
// one is entry i's halves 2l and 2l + 1 of the step, of the high one its halves 16 + 2l and 17 + 2l.
// Entry p of list e is id = order[e * capacity + p]; it reads row id / divisor of x (FP32, k values), and
// with swiglu takes SiLU(x) * up of row id, as f16_pack computes it; FP16 rounds to nearest even.
// Grid: (experts, tiles of the longest possible list, 1); work-group of 8 subgroups of 8, subgroup s
// taking steps s, s + 8, ... of the tile.
#pragma OPENCL EXTENSION cl_khr_fp16 : enable
#pragma OPENCL EXTENSION cl_intel_subgroups : enable
__attribute__((intel_reqd_sub_group_size(8), reqd_work_group_size(64, 1, 1)))
kernel void moe_tile_f16(global const float* restrict x, global const float* restrict up, global const uint* restrict counts,
                         global const uint* restrict order, global const uint* restrict starts, global uint* restrict tiles,
                         uint k, uint capacity, uint divisor, uint swiglu) {
  const uint expert = get_group_id(0), tile = get_group_id(1), lane = get_sub_group_local_id();
  const uint count = counts[expert];
  if (tile * 8 >= count) return;
  const uint live = min(count - tile * 8, 8u);
  global const uint* list = order + (size_t)expert * capacity + tile * 8;
  global uint* out = tiles + (size_t)(starts[expert] + tile * 8) * (k / 2);
  for (uint g = get_sub_group_id(); g < k / 32; g += 8) {
    uint lo[8], hi[8];
    #pragma unroll
    for (uint i = 0; i < 8; ++i) {
      const uint id = list[min(i, live - 1)];
      // Lane l: values 2l, 2l + 1 and 16 + 2l, 17 + 2l of the step.
      global const float* row = x + (size_t)(id / divisor) * k + g * 32 + 2 * lane;
      float2 a = vload2(0, row), b = vload2(0, row + 16);
      if (swiglu) {
        global const float* gating = up + (size_t)id * k + g * 32 + 2 * lane;
        a = a * native_recip(1.0f + native_exp(-a)) * vload2(0, gating);
        b = b * native_recip(1.0f + native_exp(-b)) * vload2(0, gating + 16);
      }
      lo[i] = as_uint(convert_half2_rte(a));
      hi[i] = as_uint(convert_half2_rte(b));
    }
    intel_sub_group_block_write8(out + g * 128, vload8(0, lo));
    intel_sub_group_block_write8(out + g * 128 + 64, vload8(0, hi));
  }
}

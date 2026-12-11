// ze-options:
// Stateful addressing: x, up, counts, order, starts and tiles are each under 4 GB.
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
#pragma OPENCL EXTENSION cl_intel_subgroups_long : enable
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
  // The tile's eight entries: x row id / divisor and up row id, found once for every step.
  // id / divisor as mul_hi(id, 2^32 / divisor rounded up): exact for id < 2^32 / divisor (ids count tokens times
  // routes), one division for the eight entries.
  const uint reciprocal = divisor > 1 ? 0xFFFFFFFFu / divisor + 1 : 0;
  uint xrow[8], uprow[8];
  #pragma unroll
  for (uint i = 0; i < 8; ++i) {
    const uint id = list[min(i, live - 1)];
    xrow[i] = (divisor > 1 ? mul_hi(id, reciprocal) : id) * k;
    uprow[i] = id * k;
  }
  // One step: lane l takes values 2l, 2l + 1 and 16 + 2l, 17 + 2l of each entry, as 64-bit block reads (lane
  // l gets the l-th pair of each 16 values). The loop is written out for each value of the uniform swiglu, so
  // no branch separates one entry's loads from the next.
  #define STEPS(SWIGLU)                                                                                    \
    for (uint g = get_sub_group_id(); g < k / 32; g += 8) {                                              \
      uint lo[8], hi[8];                                                                                 \
      _Pragma("unroll")                                                                                  \
      for (uint i = 0; i < 8; ++i) {                                                                     \
        global const ulong* row = (global const ulong*)(x + xrow[i] + g * 32);                           \
        float2 a = as_float2(intel_sub_group_block_read_ul(row));                                        \
        float2 b = as_float2(intel_sub_group_block_read_ul(row + 8));                                    \
        if (SWIGLU) {                                                                                    \
          global const ulong* gating = (global const ulong*)(up + uprow[i] + g * 32);                    \
          a = a * native_recip(1.0f + native_exp(-a)) * as_float2(intel_sub_group_block_read_ul(gating));     \
          b = b * native_recip(1.0f + native_exp(-b)) * as_float2(intel_sub_group_block_read_ul(gating + 8)); \
        }                                                                                                \
        lo[i] = as_uint(convert_half2_rte(a));                                                           \
        hi[i] = as_uint(convert_half2_rte(b));                                                           \
      }                                                                                                  \
      intel_sub_group_block_write8(out + g * 128, vload8(0, lo));                                        \
      intel_sub_group_block_write8(out + g * 128 + 64, vload8(0, hi));                                   \
    }
  if (swiglu) STEPS(1) else STEPS(0)
}

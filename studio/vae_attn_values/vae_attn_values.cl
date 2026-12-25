// ze-options:
// out = p v on the matrix engine, as the blocked FP16 input of the attention's projection. Grid (query tiles,
// groups): 8 queries by 16 channels a subgroup, over every key group. Stateful addressing.
#pragma OPENCL EXTENSION cl_intel_subgroup_matrix_multiply_accumulate : enable
#pragma OPENCL EXTENSION cl_khr_fp16 : enable
#pragma OPENCL EXTENSION cl_intel_subgroups : enable
#pragma OPENCL EXTENSION cl_intel_subgroups_long : enable
#define SG8 __attribute__((intel_reqd_sub_group_size(8), reqd_work_group_size(8, 1, 1)))

SG8 kernel void vae_attn_values(global const uint* restrict p, global const uint* restrict v, global uint* restrict y,
                                uint key_groups, uint groups, uint tokens_wide, uint width, uint stride, uint plane) {
  const uint tile = get_group_id(0), g = get_group_id(1);
  float8 even = (float8)(0.0f), odd = (float8)(0.0f);
  for (uint kg = 0; kg < key_groups; ++kg) {
    const int8 weights = as_int8(intel_sub_group_block_read8(p + ((size_t)tile * key_groups + kg) * 64));
    global const uint* tiles = v + ((size_t)kg * groups + g) * 128;
    even = intel_sub_group_f16_f16_matrix_mad_k16(weights, as_int8(intel_sub_group_block_read8(tiles)), even);
    odd = intel_sub_group_f16_f16_matrix_mad_k16(weights, as_int8(intel_sub_group_block_read8(tiles + 64)), odd);
  }
  float e[8], o[8];
  vstore8(even, 0, e);
  vstore8(odd, 0, o);
  #pragma unroll
  for (uint i = 0; i < 8; ++i) {
    const uint token = tile * 8 + i, row = token / tokens_wide, column = token % tokens_wide;
    if (column >= width) continue;
    intel_sub_group_block_write(y + (g * (size_t)plane + (size_t)(row + 1) * stride + column + 1) * 8,
                                as_uint(convert_half2_rte((float2)(e[i], o[i]))));
  }
}

// ze-options:
// scores[query][key] = q . k * scale, 8 queries by 8 keys a subgroup on the matrix engine (vae_attn_pack's
// operands). Grid (query tiles, key tiles). Stateful addressing.
#pragma OPENCL EXTENSION cl_intel_subgroup_matrix_multiply_accumulate : enable
#pragma OPENCL EXTENSION cl_khr_fp16 : enable
#pragma OPENCL EXTENSION cl_intel_subgroups : enable
#pragma OPENCL EXTENSION cl_intel_subgroups_long : enable
#define SG8 __attribute__((intel_reqd_sub_group_size(8), reqd_work_group_size(8, 1, 1)))

SG8 kernel void vae_attn_scores(global const uint* restrict q, global const uint* restrict k, global float* restrict scores,
                                uint tiles, uint groups, float scale) {
  const uint query = get_group_id(0), key = get_group_id(1);
  float8 sum = (float8)(0.0f);
  for (uint g = 0; g < groups; ++g)
    sum = intel_sub_group_f16_f16_matrix_mad_k16(as_int8(intel_sub_group_block_read8(q + ((size_t)query * groups + g) * 64)),
                                                 as_int8(intel_sub_group_block_read8(k + ((size_t)key * groups + g) * 64)), sum);
  // Lane = key, element = query: each element is eight consecutive keys of one query.
  float values[8];
  vstore8(sum * scale, 0, values);
  #pragma unroll
  for (uint i = 0; i < 8; ++i)
    intel_sub_group_block_write((global uint*)(scores + ((size_t)query * 8 + i) * (tiles * 8) + key * 8), as_uint(values[i]));
}

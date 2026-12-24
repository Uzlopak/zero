// ze-options:
// Softmax of each query's scores over the tokens inside the image (column < width), as the FP16 A operands
// p[query tile][key group][8 queries][16 keys]. Grid (tokens), one query a subgroup. Stateful addressing.
#pragma OPENCL EXTENSION cl_khr_fp16 : enable
#pragma OPENCL EXTENSION cl_intel_subgroups : enable
#pragma OPENCL EXTENSION cl_intel_subgroups_long : enable
#define SG8 __attribute__((intel_reqd_sub_group_size(8), reqd_work_group_size(8, 1, 1)))

SG8 kernel void vae_softmax(global const float* restrict scores, global half* restrict p, uint tokens, uint tokens_wide,
                            uint width) {
  const uint query = get_group_id(0), lane = get_sub_group_local_id(), key_groups = (tokens + 15) / 16;
  global const float* row = scores + (size_t)query * tokens;
  const bool masks = width < tokens_wide;
  float peak = -INFINITY;
  for (uint key = lane; key < tokens; key += 8)
    if (!masks || key % tokens_wide < width) peak = max(peak, row[key]);
  peak = sub_group_reduce_max(peak);
  float sum = 0.0f;
  for (uint key = lane; key < tokens; key += 8)
    if (!masks || key % tokens_wide < width) sum += exp(row[key] - peak);
  const float inverse = 1.0f / sub_group_reduce_add(sum);
  global half* out = p + (size_t)(query / 8) * key_groups * 128 + (query % 8) * 16;
  for (uint key = lane; key < tokens; key += 8) {
    const float weight = !masks || key % tokens_wide < width ? exp(row[key] - peak) * inverse : 0.0f;
    vstore_half_rte(weight, (size_t)(key / 16) * 128 + key % 16, out);
  }
}

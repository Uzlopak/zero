// ze-options:
// moe_group emits each expert's routes in token order. The high bits rank
// by last token, the low 11 by count (at most 1024). Zero still means idle.
// One native SIMD8 subgroup per expert, using uniform scalar loads.
__attribute__((intel_reqd_sub_group_size(8), reqd_work_group_size(8, 1, 1)))
kernel void vision_expert_rank(global const uint* counts, global const uint* order,
                               global uint* scores, uint stride, uint shift) {
  const uint e=get_group_id(0), count=counts[e];
  if (!get_local_id(0))
    scores[e]=count ? ((order[e*stride+count-1] >> shift) << 11) + count : 0;
}

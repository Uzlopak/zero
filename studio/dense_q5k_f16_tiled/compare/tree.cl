#pragma OPENCL EXTENSION cl_intel_subgroup_matrix_multiply_accumulate : enable
#pragma OPENCL EXTENSION cl_khr_fp16 : enable
__attribute__((intel_reqd_sub_group_size(8), reqd_work_group_size(8,1,1)))
kernel void dp(global const uint* a, global const uint* b, global const float* acc, global float* y) {
  const uint g=get_group_id(0)*64, l=get_sub_group_local_id();
  int8 x=as_int8(intel_sub_group_block_read8(a+g)), w=as_int8(intel_sub_group_block_read8(b+g));
  float8 c=as_float8(intel_sub_group_block_read8((global const uint*)acc+g));
  float8 r=intel_sub_group_f16_f16_matrix_mad_k16(x,w,c);
  intel_sub_group_block_write8((global uint*)y+g,as_uint8(r));
}

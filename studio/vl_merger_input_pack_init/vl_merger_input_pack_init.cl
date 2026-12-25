// ze-options:
#pragma OPENCL EXTENSION cl_khr_fp16 : enable
__attribute__((intel_reqd_sub_group_size(8),reqd_work_group_size(256,1,1)))
kernel void vl_merger_input_pack_init(global const float* input,global uint* output,uint words,global uint* flag) {
  uint i=get_global_id(0); if(i<words) output[i]=as_uint(convert_half2_rte(vload2(0,input+i*2)));
  if(i==0) *flag=1;
}

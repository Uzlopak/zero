// ze-options:
__attribute__((intel_reqd_sub_group_size(8),reqd_work_group_size(256,1,1)))
kernel void vl_merger_bias(global const float* input,global const float* bias,global float* output,uint count,uint width) {
  uint i=get_global_id(0); if(i<count) output[i]=input[i]+bias[i%width];
}

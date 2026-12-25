// ze-options:
#pragma OPENCL FP_CONTRACT OFF
__attribute__((intel_reqd_sub_group_size(8),reqd_work_group_size(128,1,1)))
kernel void vl_attn_projection_epilogue(global float* values,global const float* bias,
    global const float* residual,uint count,uint mode) {
  uint i=get_global_id(0);
  if(i<count) {
    float value=values[i]+bias[i%1152];
    if(mode==2) value=value+residual[i];
    values[i]=value;
  }
}

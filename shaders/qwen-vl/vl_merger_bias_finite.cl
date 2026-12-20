// ze-options:
__attribute__((intel_reqd_sub_group_size(8),reqd_work_group_size(256,1,1)))
kernel void vl_merger_bias_finite(global float* output,global const float* bias,uint count,global uint* flag) {
  uint i=get_global_id(0); if(i>=count) return;
  float x=output[i]+bias[i%2048]; output[i]=x;
  if((as_uint(x)&0x7f800000u)==0x7f800000u) atomic_and((volatile global uint*)flag,0u);
}

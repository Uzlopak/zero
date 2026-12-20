// ze-options: -cl-mad-enable
__attribute__((intel_reqd_sub_group_size(8),reqd_work_group_size(256,1,1)))
kernel void vl_merger_gelu_mad(global const float* input,global float* output,uint count) {
  uint i=get_global_id(0); if(i>=count) return;
  float x=input[i];
  float z=(0.79788456080286535588f*x)*fma(x*x,0.044715f,1.0f);
  output[i]=(0.5f*x)*(1.0f+tanh(z));
}

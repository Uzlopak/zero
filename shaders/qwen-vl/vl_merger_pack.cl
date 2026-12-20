// ze-options: -cl-mad-enable
#pragma OPENCL EXTENSION cl_khr_fp16 : enable
__attribute__((intel_reqd_sub_group_size(8),reqd_work_group_size(256,1,1)))
kernel void vl_merger_pack(global const float* input,global const float* bias,global uint* output,uint words) {
  uint i=get_global_id(0); if(i>=words) return;
  float2 x=vload2(0,input+i*2)+vload2(0,bias+(i%2304)*2);
  float2 z=(0.79788456080286535588f*x)*fma(x*x,(float2)(0.044715f),(float2)(1.0f));
  float2 y=(0.5f*x)*(1.0f+tanh(z));
  output[i]=as_uint(convert_half2_rte(y));
}

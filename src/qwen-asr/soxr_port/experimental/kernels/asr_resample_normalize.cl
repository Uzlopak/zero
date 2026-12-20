#pragma OPENCL FP_CONTRACT OFF
__attribute__((intel_reqd_sub_group_size(8)))
kernel void asr_resample_normalize(global float* input,global const float* maximum,uint count) {
  const size_t i=get_global_id(0);if(i>=count)return;
  const float peak=maximum[0];float x=input[i];if(peak>1.f)x/=peak;
  if(x < -1.f)x=-1.f;if(x > 1.f)x=1.f;input[i]=x;
}

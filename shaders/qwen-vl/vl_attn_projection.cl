// ze-options:
#pragma OPENCL EXTENSION cl_intel_subgroup_matrix_multiply_accumulate : enable
#pragma OPENCL EXTENSION cl_khr_fp16 : enable
#pragma OPENCL EXTENSION cl_intel_subgroups : enable
#pragma OPENCL FP_CONTRACT OFF
__attribute__((intel_reqd_sub_group_size(8), reqd_work_group_size(128,1,1)))
kernel void vl_attn_projection(global const float* input,global const uint* weight,
    global const float* bias,global const float* residual,global float* output,uint rows,uint mode) {
  const uint lane=get_sub_group_local_id(), channel=get_group_id(0)*128+get_sub_group_id()*8+lane;
  const uint first=get_group_id(1)*32;
  if(channel>=1152 || first>=rows) return;
  float8 sum[4]={(float8)(0.0f),(float8)(0.0f),(float8)(0.0f),(float8)(0.0f)};
  #pragma nounroll
  for(uint block=0;block<72;++block) {
    int8 right=as_int8(vload8(0,weight+channel*576+block*8));
    #pragma unroll
    for(uint tile=0;tile<4;++tile) {
      uint a[8];
      #pragma unroll
      for(uint t=0;t<8;++t) {
        uint row=min(first+tile*8+t,rows-1);
        float2 v=vload2(0,input+row*1152+block*16+lane*2);
        a[t]=as_uint(convert_half2_rte(v));
      }
      sum[tile]=intel_sub_group_f16_f16_matrix_mad_k16(as_int8(vload8(0,a)),right,sum[tile]);
    }
  }
  #pragma unroll
  for(uint tile=0;tile<4;++tile) for(uint t=0;t<8;++t) {
    uint row=first+tile*8+t;
    if(row<rows) {
      float value=sum[tile][t];
      if(mode>=1) value=value+bias[channel];
      if(mode>=2) value=value+residual[row*1152+channel];
      output[row*1152+channel]=value;
    }
  }
}

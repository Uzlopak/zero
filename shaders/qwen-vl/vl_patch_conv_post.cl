// ze-options:
// Four eight-patch tiles share each temporal weight panel. The FP32 sums of
// the two temporal projections remain independent until their final addition.
#pragma OPENCL EXTENSION cl_intel_subgroup_matrix_multiply_accumulate : enable
#pragma OPENCL EXTENSION cl_khr_fp16 : enable
#pragma OPENCL EXTENSION cl_intel_subgroups : enable
__attribute__((intel_reqd_sub_group_size(8), reqd_work_group_size(128,1,1)))
kernel void vl_patch_conv_post(global const uint* input, global const uint* weight0,
                                global const uint* weight1, global const float* bias, global const float* pos, global float* output, uint rows) {
  const uint lane=get_sub_group_local_id(), subgroup=get_sub_group_id();
  const uint channel=get_group_id(0)*128+subgroup*8+lane;
  const uint first=get_group_id(1)*32;
  if (channel>=1152 || first>=rows) return;
  float8 s0[4]={(float8)(0.0f),(float8)(0.0f),(float8)(0.0f),(float8)(0.0f)};
  float8 s1[4]={(float8)(0.0f),(float8)(0.0f),(float8)(0.0f),(float8)(0.0f)};
  #pragma nounroll
  for (uint block=0;block<48;++block) {
    const int8 right0=as_int8(vload8(0,weight0+channel*384+block*8));
    const int8 right1=as_int8(vload8(0,weight1+channel*384+block*8));
    #pragma unroll
    for (uint tile=0;tile<4;++tile) {
      uint a[8];
      #pragma unroll
      for (uint t=0;t<8;++t) {
        const uint row=min(first+tile*8+t,rows-1);
        // k/2 indexes the packed FP16 word and k&1 selects its half.
        a[t]=input[row*384+block*8+lane];
      }
      const int8 left=as_int8(vload8(0,a));
      s0[tile]=intel_sub_group_f16_f16_matrix_mad_k16(left,right0,s0[tile]);
      s1[tile]=intel_sub_group_f16_f16_matrix_mad_k16(left,right1,s1[tile]);
    }
  }
  #pragma unroll
  for (uint tile=0;tile<4;++tile) for (uint t=0;t<8;++t)
    if (first+tile*8+t<rows) output[(first+tile*8+t)*1152+channel]=((s0[tile][t]+s1[tile][t])+bias[channel])+pos[(first+tile*8+t)*1152+channel];
}

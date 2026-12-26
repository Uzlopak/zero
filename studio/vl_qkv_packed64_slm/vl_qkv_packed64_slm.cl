// ze-options:
#pragma OPENCL EXTENSION cl_intel_subgroup_matrix_multiply_accumulate : enable
#pragma OPENCL EXTENSION cl_khr_fp16 : enable
#pragma OPENCL EXTENSION cl_intel_subgroups : enable
__attribute__((intel_reqd_sub_group_size(8),reqd_work_group_size(128,1,1)))
kernel void vl_qkv_packed64_slm(global const uint* input,global const uint* weight,
  global const float* restrict bias,global float* restrict output,uint rows) {
  // Groups are {block of 64 rows in a pass, chunk of 128 channels, pass of 32 blocks}: rows first inside a pass.
  const uint tid=get_local_id(0), lane=get_sub_group_local_id(), channel=get_group_id(1)*128+get_sub_group_id()*8+lane;
  const uint first=(get_group_id(2)*32+get_group_id(0))*64; const float bias_value=bias[channel];
  if(first>=rows) return;
  local uint tile_data[512];
  float8 sum[8]={(float8)(0.0f),(float8)(0.0f),(float8)(0.0f),(float8)(0.0f),
                 (float8)(0.0f),(float8)(0.0f),(float8)(0.0f),(float8)(0.0f)};
  #pragma nounroll
  for(uint block=0;block<72;++block) {
    // Eight hardware SIMD8 lanes access consecutive packed words in one row,
    // keeping their SLM accesses contiguous across banks. Each word has two FP16 values.
    for(uint i=tid;i<512;i+=128) {
      uint row=min(first+i/8,rows-1), word=i%8;
      tile_data[i]=input[row*576+block*8+word];
    }
    barrier(CLK_LOCAL_MEM_FENCE);
    int8 right=as_int8(vload8(0,weight+channel*576+block*8));
    #pragma unroll
    for(uint t=0;t<8;++t) {
      uint a[8];
      #pragma unroll
      for(uint r=0;r<8;++r) a[r]=tile_data[(t*8+r)*8+lane];
      sum[t]=intel_sub_group_f16_f16_matrix_mad_k16(as_int8(vload8(0,a)),right,sum[t]);
    }
    barrier(CLK_LOCAL_MEM_FENCE);
  }
  #pragma unroll
  for(uint t=0;t<8;++t) for(uint r=0;r<8;++r)
    if(first+t*8+r<rows) output[(first+t*8+r)*3456+channel]=sum[t][r]+bias_value;
}

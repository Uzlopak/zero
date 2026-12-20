#pragma OPENCL FP_CONTRACT OFF
#pragma OPENCL EXTENSION cl_intel_subgroup_matrix_multiply_accumulate : enable
#pragma OPENCL EXTENSION cl_intel_subgroups : enable
#pragma OPENCL EXTENSION cl_khr_fp16 : enable
__attribute__((reqd_work_group_size(128,1,1),intel_reqd_sub_group_size(8)))
__kernel void vl_attention(__global const float* qkv,__global float* output,uint rows,float scale_arg) {
  const uint query=get_group_id(0),head=get_group_id(1),lane=get_local_id(0);
  __local float score[128], reduction[128];
  float max_old=-INFINITY, den=0.0f; float8 acc=(float8)(0.0f);
  const float scale=native_recip(scale_arg);
  // Each workgroup owns one query and head; all 128-key tiles are visited in order.
  // Preserve the reference's separate FP32 denominator and rounded FP16 V operand.
  for(uint base=0;base<rows;base+=128) {
    const uint key=base+lane;
    float8 dots=(float8)(0.0f);
    for(uint block=0;block<5;++block) {
      uint kv[8];
      for(uint p=0;p<8;++p) {
        uint c=block*16+p*2;
        float2 k=(float2)(0.0f);
        if(key<rows && c<72) k=vload2(0,qkv+key*3456+1152+head*72+c);
        kv[p]=as_uint(convert_half2_rte(k));
      }
      uint qc=block*16+(lane%8)*2;
      float2 q=(float2)(0.0f);
      if(qc<72) q=vload2(0,qkv+query*3456+head*72+qc);
      uint qq=as_uint(convert_half2_rte(q));
      int8 qa=(int8)(qq,qq,qq,qq,qq,qq,qq,qq);
      dots=intel_sub_group_f16_f16_matrix_mad_k16(qa,as_int8(vload8(0,kv)),dots);
    }
    score[lane]=key<rows?dots.s0:-INFINITY;
    reduction[lane]=fmax(max_old,score[lane]);
    barrier(CLK_LOCAL_MEM_FENCE);
    for(uint step=64;step;step/=2) { if(lane<step) reduction[lane]=fmax(reduction[lane],reduction[lane+step]); barrier(CLK_LOCAL_MEM_FENCE); }
    const float max_new=reduction[0];
    barrier(CLK_LOCAL_MEM_FENCE);
    float ex=key<rows?native_exp2((score[lane]-max_new)*scale*1.442695f):0.0f;
    score[lane]=convert_float(convert_half_rte(ex));
    reduction[lane]=ex;
    barrier(CLK_LOCAL_MEM_FENCE);
    float partial=0.0f; if(lane<8) for(uint j=0;j<16;++j) partial+=reduction[lane*16+j]; barrier(CLK_LOCAL_MEM_FENCE);
    const float factor=base?native_exp2(scale*1.442695f*(max_old-max_new)):0.0f;
    den=den*factor+partial; acc=acc*factor;
    float8 contribution=(float8)(0.0f);
    if(lane<72) for(uint block=0;block<8;++block) {
      uint vv[8];
      for(uint p=0;p<8;++p) {
        uint key0=base+block*16+p*2;
        float x=key0<rows?qkv[key0*3456+2304+head*72+lane]:0.0f;
        float y=key0+1<rows?qkv[(key0+1)*3456+2304+head*72+lane]:0.0f;
        vv[p]=as_uint(convert_half2_rte((float2)(x,y)));
      }
      uint ix=block*16+(lane%8)*2;
      uint pp=as_uint(convert_half2_rte((float2)(score[ix],score[ix+1])));
      int8 pa=(int8)(pp,pp,pp,pp,pp,pp,pp,pp);
      contribution=intel_sub_group_f16_f16_matrix_mad_k16(pa,as_int8(vload8(0,vv)),contribution);
    }
    acc=acc+contribution;
    max_old=max_new;
    barrier(CLK_LOCAL_MEM_FENCE);
  }
  if(lane<8) reduction[lane]=den;
  barrier(CLK_LOCAL_MEM_FENCE);
  den=0.0f; for(uint j=0;j<8;++j) den+=reduction[j];
  if(lane<72) output[query*1152+head*72+lane]=convert_float(convert_half_rte(acc.s0*native_recip(den)));
}

// ze-options:
#pragma OPENCL FP_CONTRACT OFF
#pragma OPENCL EXTENSION cl_intel_subgroup_matrix_multiply_accumulate : enable
#pragma OPENCL EXTENSION cl_intel_subgroups : enable
#pragma OPENCL EXTENSION cl_khr_fp16 : enable
__attribute__((reqd_work_group_size(128,1,1),intel_reqd_sub_group_size(8)))
__kernel void vl_attention_interleaved_qslm(__global const float* qkv,__global const uint* packed,
                                       __global float* output,uint rows,uint kwords,float scale_arg) {
  const uint lid=get_local_id(0), sg=lid/8, lane=lid%8, qt=sg/4, sub=sg%4;
  const uint query0=get_group_id(0)*32+qt*8, head=get_group_id(1);
  __local float score[32*128], reduction[32*4], maximum[32], factor[32], den[32*8];
  __local uint qcache[32*40];
  float8 accum[3];
  #pragma unroll
  for(uint j=0;j<3;++j) accum[j]=(float8)(0.0f);
  const float scale=native_recip(scale_arg);
  if(lid<32) maximum[lid]=-INFINITY;
  for(uint i=lid;i<32*8;i+=128) den[i]=0.0f;
  for(uint z=lid;z<32*40;z+=128) {
    uint q=z/40, word=z%40, row=get_group_id(0)*32+q, c=word*2;
    float2 value=(float2)(0.0f);
    if(row<rows && c<72) value=vload2(0,qkv+row*3456+head*72+c);
    qcache[z]=as_uint(convert_half2_rte(value));
  }
  barrier(CLK_LOCAL_MEM_FENCE);
  for(uint base=0;base<rows;base+=128) {
    float8 max_part=(float8)(-INFINITY);
    #pragma nounroll
    for(uint kb=0;kb<4;++kb) {
      uint key=kb*32+sub*8+lane;
      float8 dots=(float8)(0.0f);
      #pragma nounroll
      for(uint block=0;block<5;++block) {
        uint qq[8];
        uint kgroups=((rows+127)/128)*16, group=(base+kb*32+sub*8)/8;
        int8 kk;
        kk=as_int8(intel_sub_group_block_read8(packed+(head*kgroups+group)*320+block*64));
        #pragma unroll
        for(uint t=0;t<8;++t) {
          // channel/2 is the word index and channel&1 selects its FP16 half.
          // A logical subgroup maps its SIMD8 hardware lanes to consecutive
          // words; the 40-word row stride shifts adjacent queries by 8 banks.
          qq[t]=qcache[(qt*8+t)*40+block*8+lane];
        }
        dots=intel_sub_group_f16_f16_matrix_mad_k16(as_int8(vload8(0,qq)),kk,dots);
      }
      #pragma unroll
      for(uint t=0;t<8;++t) {
        uint q=qt*8+t; float x=(base+key<rows)?dots[t]:-INFINITY;
        score[q*128+key]=x; max_part[t]=fmax(max_part[t],x);
      }
    }
    #pragma unroll
    for(uint t=0;t<8;++t) {
      float m=sub_group_reduce_max(max_part[t]);
      if(lane==0) reduction[(qt*8+t)*4+sub]=m;
    }
    barrier(CLK_LOCAL_MEM_FENCE);
    if(sub==0) {
      uint q=qt*8+lane; float m=maximum[q];
      for(uint p=0;p<4;++p) m=fmax(m,reduction[q*4+p]);
      factor[q]=base?native_exp2(scale*1.442695f*(maximum[q]-m)):0.0f;
      maximum[q]=m;
    }
    barrier(CLK_LOCAL_MEM_FENCE);
    #pragma nounroll
    for(uint kb=0;kb<4;++kb) {
      uint key=kb*32+sub*8+lane;
      #pragma unroll
      for(uint t=0;t<8;++t) {
        uint q=qt*8+t; float x=score[q*128+key];
        score[q*128+key]=base+key<rows?native_exp2((x-maximum[q])*scale*1.442695f):0.0f;
      }
    }
    barrier(CLK_LOCAL_MEM_FENCE);
    {
      uint q=qt*8+lane;
      #pragma unroll
      for(uint j=0;j<2;++j) {
        uint part=sub*2+j; float sum=0.0f;
        for(uint k=0;k<16;++k) sum+=score[q*128+part*16+k];
        den[q*8+part]=den[q*8+part]*factor[q]+sum;
      }
    }
    barrier(CLK_LOCAL_MEM_FENCE);
    #pragma nounroll
    for(uint kb=0;kb<4;++kb) {
      uint key=kb*32+sub*8+lane;
      #pragma unroll
      for(uint t=0;t<8;++t) {
        uint q=qt*8+t; score[q*128+key]=convert_float(convert_half_rte(score[q*128+key]));
      }
    }
    barrier(CLK_LOCAL_MEM_FENCE);
    float8 f=(float8)(factor[qt*8],factor[qt*8+1],factor[qt*8+2],factor[qt*8+3],
                      factor[qt*8+4],factor[qt*8+5],factor[qt*8+6],factor[qt*8+7]);
    #pragma unroll
    for(uint cg=0;cg<3;++cg) {
      uint c=cg*32+sub*8+lane;
      accum[cg]*=f;
      float8 contribution=(float8)(0.0f);
      if(c<72) {
        #pragma nounroll
        for(uint block=0;block<8;++block) {
        uint pp[8], vgroups=((rows+127)/128)*8, vgroup=base/16+block, cgroup=cg*4+sub;
        int8 vv;
        vv=as_int8(intel_sub_group_block_read8(packed+kwords+((head*vgroups+vgroup)*9+cgroup)*64));
        uint ix=block*16+lane*2;
        #pragma unroll
        for(uint t=0;t<8;++t) pp[t]=as_uint(convert_half2_rte((float2)(score[(qt*8+t)*128+ix],score[(qt*8+t)*128+ix+1])));
        contribution=intel_sub_group_f16_f16_matrix_mad_k16(as_int8(vload8(0,pp)),vv,contribution);
      }
      }
      accum[cg]+=contribution;
    }
    barrier(CLK_LOCAL_MEM_FENCE);
  }
  if(sub==0) {
    uint q=qt*8+lane; float sum=0.0f;
    for(uint j=0;j<8;++j) sum+=den[q*8+j];
    factor[q]=native_recip(sum);
  }
  barrier(CLK_LOCAL_MEM_FENCE);
  #pragma unroll
  for(uint cg=0;cg<3;++cg) {
    uint c=cg*32+sub*8+lane;
    if(c<72) {
      #pragma unroll
      for(uint t=0;t<8;++t) if(query0+t<rows)
        output[(query0+t)*1152+head*72+c]=convert_float(convert_half_rte(accum[cg][t]*factor[qt*8+t]));
    }
  }
}

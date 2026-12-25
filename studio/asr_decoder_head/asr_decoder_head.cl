// ze-options:
#pragma OPENCL FP_CONTRACT OFF
#pragma OPENCL EXTENSION cl_intel_subgroups : enable
static float fp(ushort x) { return as_float((uint)x<<16); }
static ushort bf(float x) {
  uint u=as_uint(x);
  return (ushort)((u+0x7fffu+((u>>16)&1u))>>16);
}
__attribute__((intel_reqd_sub_group_size(8),reqd_work_group_size(128,1,1)))
kernel void asr_decoder_head(global const ushort* input,global const ushort* weights,
                             global ushort* out,uint tiled) {
  uint lane=get_sub_group_local_id(),sg=get_sub_group_id(),id=get_group_id(0)*16+sg;
  // Each hardware SIMD8 lane accumulates one eight-channel stripe per 64 values.
  float8 acc=0.f;
  for(uint k=lane*8;k<1024;k+=64) {
    ushort8 a=vload8(0,input+k),w=vload8(0,weights+id*1024+k);
    #pragma unroll
    for(uint j=0;j<8;++j) acc[j]=fma(fp(a[j]),fp(w[j]),acc[j]);
  }
  #pragma unroll
  for(uint mask=4;mask;mask>>=1) {
    #pragma unroll
    for(uint j=0;j<8;++j) acc[j]+=intel_sub_group_shuffle_xor(acc[j],mask);
  }
  float4 v=acc.lo+acc.hi; float2 z=v.lo+v.hi;
  ushort score=bf(z.x+z.y);
  if(!tiled) {
    if(!lane) out[id]=score;
    return;
  }
  local ushort scores[16];
  if(!lane) scores[sg]=score;
  barrier(CLK_LOCAL_MEM_FENCE);
  if(!get_local_id(0)) {
    uint best=0;
    for(uint j=1;j<16;++j) if(fp(scores[j])>fp(scores[best])) best=j;
    ((global uint2*)out)[get_group_id(0)]=(uint2)(scores[best],id+best);
  }
}

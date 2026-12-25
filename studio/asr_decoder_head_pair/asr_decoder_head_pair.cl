// ze-options:
#pragma OPENCL FP_CONTRACT OFF
#pragma OPENCL EXTENSION cl_intel_subgroups : enable
static float fp(ushort x) { return as_float((uint)x<<16); }
static ushort score(float8 acc) {
  #pragma unroll
  for(uint mask=4;mask;mask>>=1) {
    #pragma unroll
    for(uint j=0;j<8;++j) acc[j]+=intel_sub_group_shuffle_xor(acc[j],mask);
  }
  float4 v=acc.lo+acc.hi; float2 z=v.lo+v.hi;
  uint u=as_uint(z.x+z.y);
  return (ushort)((u+0x7fffu+((u>>16)&1u))>>16);
}
__attribute__((intel_reqd_sub_group_size(8),reqd_work_group_size(128,1,1)))
kernel void asr_decoder_head_pair(global const ushort* x,global const ushort* y,global const ushort* weights,
                                  global ushort* out0,global ushort* out1,uint tiled) {
  uint lane=get_sub_group_local_id(),sg=get_sub_group_id(),id=get_group_id(0)*16+sg;
  // Same eight-channel stripes and butterfly as the single-row head.
  float8 a=0.f,b=0.f;
  for(uint k=lane*8;k<1024;k+=64) {
    ushort8 p=vload8(0,x+k),q=vload8(0,y+k),w=vload8(0,weights+id*1024+k);
    #pragma unroll
    for(uint j=0;j<8;++j) {
      a[j]=fma(fp(p[j]),fp(w[j]),a[j]);
      b[j]=fma(fp(q[j]),fp(w[j]),b[j]);
    }
  }
  ushort2 v=(ushort2)(score(a),score(b));
  if(!tiled) {
    if(!lane) { out0[id]=v.x; out1[id]=v.y; }
    return;
  }
  local ushort2 scores[16];
  if(!lane) scores[sg]=v;
  barrier(CLK_LOCAL_MEM_FENCE);
  if(!get_local_id(0)) {
    uint i=0,k=0;
    for(uint j=1;j<16;++j) {
      if(fp(scores[j].x)>fp(scores[i].x)) i=j;
      if(fp(scores[j].y)>fp(scores[k].y)) k=j;
    }
    ((global uint2*)out0)[get_group_id(0)]=(uint2)(scores[i].x,id+i);
    ((global uint2*)out1)[get_group_id(0)]=(uint2)(scores[k].y,id+k);
  }
}

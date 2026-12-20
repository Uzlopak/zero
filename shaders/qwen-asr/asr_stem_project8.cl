// ze-options:
#pragma OPENCL FP_CONTRACT OFF
static ushort bf(float x) {
  uint u=as_uint(x);
  return (ushort)((u+0x7fffu+((u>>16)&1u))>>16);
}
static float fp(ushort x) { return as_float((uint)x<<16); }
__attribute__((intel_reqd_sub_group_size(8),reqd_work_group_size(8,8,1)))
kernel void asr_stem_project8(global const uint* input, global const uint* weights,
                             global const ushort* pos, global ushort* out, uint first, uint rows) {
  uint c=get_global_id(0), t=get_group_id(2)*8, part=get_local_id(1);
  if (t>=rows) return;
  // Each hardware SIMD8 subgroup accumulates a 1024-element reference
  // block. Its lanes address adjacent channels in each eight-word SLM row.
  local float partial[8][8][8];
  float8 sum=0.f;
  #pragma nounroll
  for (uint k=part*512;k<min(3840u,(part+1)*512);k+=8) {
    uint8 pairs[8];
    #pragma unroll
    for (uint j=0;j<8;++j)
      pairs[j]=vload8(0,input+min(t+j,rows-1)*3840+k);
    #pragma unroll
    for (uint m=0;m<8;++m) {
      uint w=weights[(k+m)*896+c];
      float l=fp((ushort)w),h=as_float(w&0xffff0000u);
      #pragma unroll
      for (uint j=0;j<8;++j) {
        uint pair=pairs[j][m];
        sum[j]=fma(fp((ushort)pair),l,sum[j]);
        sum[j]=fma(as_float(pair&0xffff0000u),h,sum[j]);
      }
    }
  }
  uint lane=get_local_id(0);
  #pragma unroll
  for (uint j=0;j<8;++j) partial[j][part][lane]=sum[j];
  barrier(CLK_LOCAL_MEM_FENCE);
  if (t+part<rows) {
    float value=partial[part][0][lane];
    #pragma unroll
    for (uint i=1;i<8;++i) value+=partial[part][i][lane];
    out[(first+t+part)*896+c]=bf(fp(bf(value))+fp(pos[(t+part)*896+c]));
  }
}

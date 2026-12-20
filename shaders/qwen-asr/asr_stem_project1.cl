// ze-options:
#pragma OPENCL FP_CONTRACT OFF
static ushort bf(float x) {
  uint u=as_uint(x);
  return (ushort)((u+0x7fffu+((u>>16)&1u))>>16);
}
static float fp(ushort x) { return as_float((uint)x<<16); }

// With a single physical time step the CPU reference uses a matrix-vector
// reduction. Preserve its 64 running sums and descending-distance tree.
__attribute__((intel_reqd_sub_group_size(8),reqd_work_group_size(8,8,1)))
kernel void asr_stem_project1(global const uint* input, global const uint* weights,
                             global const ushort* pos, global ushort* out) {
  uint c=get_global_id(0), part=get_local_id(1), lane=get_local_id(0);
  float8 sum=0.f;
  #pragma nounroll
  for (uint k=part*4;k<3840;k+=32) {
    uint4 pairs=vload4(0,input+k);
    #pragma unroll
    for (uint m=0;m<4;++m) {
      uint w=weights[(k+m)*896+c];
      sum[2*m]=fma(fp((ushort)pairs[m]),fp((ushort)w),sum[2*m]);
      sum[2*m+1]=fma(as_float(pairs[m]&0xffff0000u),as_float(w&0xffff0000u),sum[2*m+1]);
    }
  }
  // Each hardware SIMD8 lane owns a consecutive channel. The stride of
  // eight FP32 words keeps both transposed SLM accesses bank-contiguous.
  local float partial[8][8][8];
  #pragma unroll
  for (uint j=0;j<8;++j) partial[part][j][lane]=sum[j];
  barrier(CLK_LOCAL_MEM_FENCE);
  float8 v;
  #pragma unroll
  for (uint j=0;j<8;++j) v[j]=partial[j][part][lane];
  float4 a=v.lo+v.hi;
  float2 b=a.lo+a.hi;
  barrier(CLK_LOCAL_MEM_FENCE);
  partial[0][part][lane]=b.x+b.y;
  barrier(CLK_LOCAL_MEM_FENCE);
  if (!part) {
    #pragma unroll
    for (uint j=0;j<8;++j) v[j]=partial[0][j][lane];
    a=v.lo+v.hi;
    b=a.lo+a.hi;
    out[c]=bf(fp(bf(b.x+b.y))+fp(pos[c]));
  }
}

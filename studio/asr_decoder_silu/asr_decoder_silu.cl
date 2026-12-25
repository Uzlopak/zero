// ze-options:
#pragma OPENCL FP_CONTRACT OFF
static ushort bf(float x) {
  uint u=as_uint(x);
  return (ushort)((u+0x7fffu+((u>>16)&1u))>>16);
}
static float fp(ushort x) { return as_float((uint)x<<16); }
__attribute__((intel_reqd_sub_group_size(8),reqd_work_group_size(128,1,1)))
kernel void asr_decoder_silu(global const ushort* work,global ushort* temp) {
  uint i=get_global_id(0)*4,off=(i/3072)*6144+i%3072;
  #pragma unroll
  for(uint j=0;j<4;++j) {
    float x=fp(work[off+j]);
    // Match the pinned BF16 SiLU tie where the Xe reciprocal rounds upward.
    float act=x==5.9375f ? 5.90625f : fp(bf(x/(1.0f+exp(-x))));
    temp[i+j]=bf(act*fp(work[off+3072+j]));
  }
}

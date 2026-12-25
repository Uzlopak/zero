// ze-options:
#pragma OPENCL FP_CONTRACT OFF
static ushort bf(float x) {
  uint u=as_uint(x);
  return (ushort)((u+0x7fffu+((u>>16)&1u))>>16);
}
static float fp(ushort x) { return as_float((uint)x<<16); }
// Exact BF16 GELU table for the nonlinear interval, after the convolution cast.
static ushort activate(float x, global const ushort* table) {
  ushort bits=bf(x);
  uint mag=bits&0x7fffu;
  if (mag<0x3b00u) return mag<0x100u ? 0 : bits-128;
  if (mag>=0x4100u) return bits>=0x8000u ? 0 : bits;
  return table[mag-0x3b00u+(bits>=0x8000u ? 1536u : 0u)];
}

__attribute__((intel_reqd_sub_group_size(8),reqd_work_group_size(96,1,1)))
kernel void asr_stem_input(global const float* mel, global const ushort* weights,
                           global const ushort* bias, global const ushort* table,
                           global ushort* out, uint frames, uint start) {
  uint c=get_global_id(0), f=get_group_id(1), t=get_group_id(2);
  float sum=0.0f;
  #pragma unroll
  for (uint ky=0;ky<3;++ky) for (uint kx=0;kx<3;++kx) {
    uint y=f*2+ky-1, x=t*2+kx-1;
    if (y<128 && x<100 && start+x<frames)
      sum+=fp(bf(mel[y*frames+start+x]))*fp(weights[c*9+ky*3+kx]);
  }
  out[(t*64+f)*480+c]=activate(sum+fp(bias[c]),table);
}

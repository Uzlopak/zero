// Derived from libsoxr cr.c and poly-fir0.h, revision 88eeb1a20a1854b47af268e972b2a8122110a924.
// Copyright (c) 2007-2016 robs@users.sourceforge.net. License: LGPL 2.1 or later.
// Full upstream notices are in src/qwen-asr/soxr_port/.
#pragma OPENCL FP_CONTRACT OFF
static float sample(global const float* inverse,long index) {
  if(index<0)return 0.f;
  const ulong i=(ulong)index;
  return inverse[(i/1488UL)*2048UL+i%1488UL];
}
__attribute__((intel_reqd_sub_group_size(8)))
kernel void asr_resample_poly_full(global const float* inverse,global const float* coefficients,
                                      global float* output,uint live,uint count) {
  const size_t id=get_global_id(0);if(id>=count)return;
  if(id>=live){output[id]=0.f;return;}
  const ulong scaled=(ulong)id*441UL,phase=scaled%160UL;
  const long pos=(long)(scaled/160UL)-5;
  float a=0.f,b=0.f,c=0.f,d=0.f;
  for(uint j=0;j<3;++j) {
    const long x=pos+j*4;const ulong w=phase*12+j*4;
    a+=sample(inverse,x)*coefficients[w]; b+=sample(inverse,x+1)*coefficients[w+1];
    c+=sample(inverse,x+2)*coefficients[w+2]; d+=sample(inverse,x+3)*coefficients[w+3];
  }
  output[id]=(c+a)+(d+b);
}

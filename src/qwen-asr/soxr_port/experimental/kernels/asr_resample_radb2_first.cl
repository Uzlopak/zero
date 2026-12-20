// Derived from PFFFT radb2_ps, libsoxr 0.1.3-28-g88eeb1a.
// Copyright (c) 2013 Julien Pommier; FFTPACK copyright (c) 2004 UCAR.
// See src/qwen-asr/soxr_port/PFFFT-FFTPACK-NOTICE.
#pragma OPENCL FP_CONTRACT OFF
#define IN(v) input[base+(size_t)(v)*4+component]
#define OUT(v,x) output[base+(size_t)(v)*4+component]=(x)
__attribute__((intel_reqd_sub_group_size(8)))
kernel void asr_resample_radb2_first(global const float* input, global const float* twiddle,
                                     global float* output, uint blocks) {
  const size_t id=get_global_id(0); if(id >= (size_t)blocks*516) return;
  const size_t block=id/516, base=block*2048, coeff=block*512;
  const uint lane=id%516, component=lane%4, kind=lane/4;
  if(kind==0) {
    const float a=IN(0),b=IN(511); OUT(0,a+b); OUT(256,a-b);
  } else if(kind==128) {
    const float a=IN(255),b=IN(256); OUT(255,a+a); OUT(511,-2.f*b);
  } else {
    const uint i=kind*2;
    const float a=IN(i-1),b=IN(511-i),c=IN(i),d=IN(512-i);
    OUT(i-1,a+b); OUT(i,c-d);
    float r=a-b, im=c+d;
    const float wr=twiddle[coeff+i-2],wi=twiddle[coeff+i-1];
    const float tmp=r*wi; r=r*wr-im*wi; im=im*wr+tmp;
    OUT(i-1+256,r); OUT(i+256,im);
  }
}

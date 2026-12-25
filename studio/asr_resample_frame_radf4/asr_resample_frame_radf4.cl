// Derived from libsoxr cr.c and PFFFT radf4_ps, revision 88eeb1a20a1854b47af268e972b2a8122110a924.
// Copyright (c) 2007-2016 robs@users.sourceforge.net; LGPL 2.1 or later.
// PFFFT copyright (c) 2013 Julien Pommier, FFTPACK copyright (c) 2004 UCAR.
// Notices: src/qwen-asr/soxr_port/.
#pragma OPENCL FP_CONTRACT OFF
static float sample(global const short* input,long source,uint frames,uint channels) {
  if(source<0 || (ulong)source>=frames)return 0.f;
  const size_t index=(size_t)source*channels;int sum=input[index];
  if(channels==2)sum+=input[index+1];
  return convert_float(sum)*(channels==2?1.f/65536.f:1.f/32768.f);
}
__attribute__((intel_reqd_sub_group_size(8)))
kernel void asr_resample_frame_radf4(global const short* input,global float* output,
                                    uint frames,uint channels,uint blocks,uint advance,uint preload) {
  const size_t id=get_global_id(0);if(id >= (size_t)blocks*512)return;
  const size_t block=id/512,lane=id%512,k=lane/4,component=lane%4,base=block*2048;
  const long start=(long)block*advance+(long)(k*4+component)-(long)preload;
  const float a0=sample(input,start,frames,channels);
  const float a1=sample(input,start+512,frames,channels);
  const float a2=sample(input,start+1024,frames,channels);
  const float a3=sample(input,start+1536,frames,channels);
  const float tr1=a1+a3,tr2=a0+a2;
  output[base+(4*k+1)*4+component]=a0-a2;
  output[base+(4*k+2)*4+component]=a3-a1;
  output[base+(4*k+0)*4+component]=tr1+tr2;
  output[base+(4*k+3)*4+component]=tr2-tr1;
}

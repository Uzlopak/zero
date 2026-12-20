// Derived from libsoxr cr.c, revision 88eeb1a20a1854b47af268e972b2a8122110a924.
// Copyright (c) 2007-2016 robs@users.sourceforge.net. License: LGPL 2.1 or later.
// Full upstream notices are in src/qwen-asr/soxr_port/.
#pragma OPENCL FP_CONTRACT OFF
__attribute__((intel_reqd_sub_group_size(8)))
kernel void asr_resample_frame_pcm16(global const short* input, global float* output,
                                     uint frames,uint channels,uint blocks,uint advance,uint preload) {
  const size_t id=get_global_id(0);if(id >= (size_t)blocks*2048)return;
  const size_t block=id/2048,j=id%2048;
  const long source=(long)block*advance+(long)j-(long)preload;
  float value=0.f;
  if(source>=0 && source<(long)frames) {
    const size_t index=(size_t)source*channels;int sum=input[index];
    if(channels==2)sum+=input[index+1];
    value=convert_float(sum)*(channels==2?1.f/65536.f:1.f/32768.f);
  }
  output[id]=value;
}

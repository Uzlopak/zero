// Derived from libsoxr cr.c, revision 88eeb1a20a1854b47af268e972b2a8122110a924.
// Copyright (c) 2007-2016 robs@users.sourceforge.net. License: LGPL 2.1 or later.
// Full upstream notices are in src/qwen-asr/soxr_port/.
#pragma OPENCL FP_CONTRACT OFF
__attribute__((intel_reqd_sub_group_size(8)))
kernel void asr_resample_gather_48000(global const float* inverse,global float* output,uint frames,uint blocks) {
  const size_t id=get_global_id(0);const ulong count=((ulong)frames+2)/3,live=((ulong)frames+1)/3;
  if(id>=count)return;
  if(id>=live)output[id]=0.f;
  else {const ulong source=(ulong)id*3;output[id]=inverse[(source/1468)*2048+source%1468];}
  (void)blocks;
}

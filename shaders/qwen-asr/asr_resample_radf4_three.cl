// Derived from PFFFT radf4_ps, libsoxr 88eeb1a20a1854b47af268e972b2a8122110a924.
// Copyright (c) 2013 Julien Pommier; FFTPACK copyright (c) 2004 UCAR.
// See src/qwen-asr/soxr_port/PFFFT-FFTPACK-NOTICE.
#pragma OPENCL FP_CONTRACT OFF
#define IN(v) input[(size_t)(v) * 4 + component]
#define OUT(v,x) output[(size_t)(v) * 4 + component] = (x)
static void run_pass(local const float* input,local float* output,global const float* twiddle,uint block,uint pass,uint index) {
  const uint ido = pass == 2 ? 4 : pass == 3 ? 16 : 64;
  const uint groups = pass == 2 ? 32 : pass == 3 ? 8 : 2;
  const uint iw = pass == 2 ? 496 : pass == 3 ? 448 : 256;
  const uint kinds = ido / 2 + 1, per_block = groups * kinds * 4;
  if(index>=per_block)return;
  uint lane=index;
  const uint component = lane % 4; lane /= 4;
  const uint kind = lane % kinds, k = lane / kinds, kk = k * ido;
  const size_t coeff = (size_t)block * 512;
  if (kind == 0) {
    const float a0 = IN(kk), a1 = IN(kk + 128), a2 = IN(kk + 256), a3 = IN(kk + 384);
    const float tr1 = a1 + a3, tr2 = a0 + a2;
    OUT(4 * kk + 2 * ido - 1, a0 - a2);
    OUT(4 * kk + 2 * ido, a3 - a1);
    OUT(4 * kk, tr1 + tr2);
    OUT(4 * kk + 4 * ido - 1, tr2 - tr1);
  } else if (kind == kinds - 1) {
    const float a = IN(ido - 1 + kk + 128), b = IN(ido - 1 + kk + 384);
    const float c = IN(ido - 1 + kk), d = IN(ido - 1 + kk + 256);
    const float ti1 = -0.7071067811865475f * (a + b);
    const float tr1 = -0.7071067811865475f * (b - a);
    OUT(ido - 1 + 4 * kk, tr1 + c);
    OUT(ido - 1 + 4 * kk + 2 * ido, c - tr1);
    OUT(4 * kk + ido, ti1 - d);
    OUT(4 * kk + 3 * ido, ti1 + d);
  } else {
    const uint i = kind * 2, ic = ido - i, pc = kk + i - 1;
    float cr2 = IN(pc + 128), ci2 = IN(pc + 129);
    float cr3 = IN(pc + 256), ci3 = IN(pc + 257);
    float cr4 = IN(pc + 384), ci4 = IN(pc + 385);
    const float wr1 = twiddle[coeff + iw + i - 2], wi1 = twiddle[coeff + iw + i - 1];
    const float wr2 = twiddle[coeff + iw + ido + i - 2], wi2 = twiddle[coeff + iw + ido + i - 1];
    const float wr3 = twiddle[coeff + iw + 2 * ido + i - 2], wi3 = twiddle[coeff + iw + 2 * ido + i - 1];
    float tmp = cr2 * wi1; cr2 = cr2 * wr1 + ci2 * wi1; ci2 = ci2 * wr1 - tmp;
    tmp = cr3 * wi2; cr3 = cr3 * wr2 + ci3 * wi2; ci3 = ci3 * wr2 - tmp;
    tmp = cr4 * wi3; cr4 = cr4 * wr3 + ci4 * wi3; ci4 = ci4 * wr3 - tmp;
    const float tr1 = cr2 + cr4, tr4 = cr4 - cr2, tr2 = IN(pc) + cr3, tr3 = IN(pc) - cr3;
    OUT(i - 1 + 4 * kk, tr1 + tr2);
    OUT(ic - 1 + 4 * kk + 3 * ido, tr2 - tr1);
    const float ti1 = ci2 + ci4, ti4 = ci2 - ci4;
    OUT(i - 1 + 4 * kk + 2 * ido, ti4 + tr3);
    OUT(ic - 1 + 4 * kk + ido, tr3 - ti4);
    const float ti2 = IN(pc + 1) + ci3, ti3 = IN(pc + 1) - ci3;
    OUT(i + 4 * kk, ti1 + ti2);
    OUT(ic + 4 * kk + 3 * ido, ti1 - ti2);
    OUT(i + 4 * kk + 2 * ido, tr4 + ti3);
    OUT(ic + 4 * kk + ido, tr4 - ti3);
  }
}
__attribute__((intel_reqd_sub_group_size(8)))
kernel void asr_resample_radf4_three(global const float* input,global const float* twiddle,global float* output,uint blocks) {
  const uint block=get_group_id(0),lane=get_local_id(0);if(block>=blocks)return;
  local float x[2048],y[2048];
  for(uint i=lane;i<2048;i+=256)x[i]=input[(size_t)block*2048+i];
  barrier(CLK_LOCAL_MEM_FENCE);
  local float* in=x;local float* out=y;
  for(uint pass=2;pass<=4;++pass) {
    const uint per=pass==2?384:pass==3?288:264;
    for(uint index=lane;index<per;index+=256)run_pass(in,out,twiddle,block,pass,index);
    barrier(CLK_LOCAL_MEM_FENCE);
    local float* temp=in;in=out;out=temp;
  }
  for(uint i=lane;i<2048;i+=256)output[(size_t)block*2048+i]=in[i];
}

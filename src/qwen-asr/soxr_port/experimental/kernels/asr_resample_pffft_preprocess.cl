// Derived from PFFFT pffft_real_preprocess, libsoxr 0.1.3-28-g88eeb1a.
// Copyright (c) 2013 Julien Pommier; FFTPACK copyright (c) 2004 UCAR.
// See src/qwen-asr/soxr_port/PFFFT-FFTPACK-NOTICE.
#pragma OPENCL FP_CONTRACT OFF
#define IN(v) input[base + (size_t)(v) * 4 + component]
#define COEF(v) coeff[((size_t)k * 6 + (v)) * 4 + component]
#define OUT(v,c,x) output[base + (size_t)(v) * 4 + (c)] = (x)
__attribute__((intel_reqd_sub_group_size(8)))
kernel void asr_resample_pffft_preprocess(global const float* input, global const float* coeff,
                                           global float* output, uint blocks) {
  const size_t id=get_global_id(0);
  if(id >= (size_t)blocks * 256) return;
  const size_t block=id/256, lane=id%256, base=block*2048;
  const uint k=lane/4, component=lane%4;
  if(k==0 && component==0) {
    const float xr0=input[base],xr1=input[base+8],xr2=input[base+16],xr3=input[base+24];
    const float xi0=input[base+4],xi1=input[base+12],xi2=input[base+20],xi3=input[base+28];
    const float s=1.4142135623730950488f;
    OUT(0,0,(xr0+xi0)+2.f*xr2); OUT(0,1,(xr0-xi0)-2.f*xi2);
    OUT(0,2,(xr0+xi0)-2.f*xr2); OUT(0,3,(xr0-xi0)+2.f*xi2);
    OUT(511,0,2.f*(xr1+xr3)); OUT(511,1,s*(xr1-xr3)-s*(xi1+xi3));
    OUT(511,2,2.f*(xi3-xi1)); OUT(511,3,-s*(xr1-xr3)-s*(xi1+xi3));
    return;
  }
  const uint j=8*k;
  float r0=IN(j),i0=IN(j+1),r1=IN(j+2),i1=IN(j+3);
  float r2=IN(j+4),i2=IN(j+5),r3=IN(j+6),i3=IN(j+7);
  const float sr0=r0+r3,dr0=r0-r3,sr1=r1+r2,dr1=r1-r2;
  const float si0=i0+i3,di0=i0-i3,si1=i1+i2,di1=i1-i2;
  r0=sr0+sr1; r2=sr0-sr1; r1=dr0-si1; r3=dr0+si1;
  i0=di0-di1; i2=di0+di1; i1=si0-dr1; i3=si0+dr1;
  float tmp=r1*COEF(1); r1=r1*COEF(0)+i1*COEF(1); i1=i1*COEF(0)-tmp;
  tmp=r2*COEF(3); r2=r2*COEF(2)+i2*COEF(3); i2=i2*COEF(2)-tmp;
  tmp=r3*COEF(5); r3=r3*COEF(4)+i3*COEF(5); i3=i3*COEF(4)-tmp;
  const uint rv=8*k-1+2*component, iv=rv+1;
  OUT(rv,0,r0); OUT(rv,1,r1); OUT(rv,2,r2); OUT(rv,3,r3);
  OUT(iv,0,i0); OUT(iv,1,i1); OUT(iv,2,i2); OUT(iv,3,i3);
}

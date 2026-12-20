// Derived from PFFFT pffft_real_finalize, libsoxr 0.1.3-28-g88eeb1a.
// Copyright (c) 2013 Julien Pommier; FFTPACK copyright (c) 2004 UCAR.
// See src/qwen-asr/soxr_port/PFFFT-FFTPACK-NOTICE.
#pragma OPENCL FP_CONTRACT OFF
#define IN(v,c) input[base + (size_t)(v) * 4 + (c)]
#define COEF(v) coeff[((size_t)k * 6 + (v)) * 4 + component]
#define OUT(v,x) output[base + ((size_t)k * 8 + (v)) * 4 + component] = (x)
__attribute__((intel_reqd_sub_group_size(8)))
kernel void asr_resample_pffft_finalize(global const float* input, global const float* coeff,
                                         global float* output, uint blocks) {
  const size_t id = get_global_id(0);
  if (id >= (size_t)blocks * 256) return;
  const size_t block = id / 256, lane = id % 256, base = block * 2048;
  const uint k = lane / 4, component = lane % 4;
  if (k == 0 && component == 0) {
    const float cr0=IN(0,0), cr1=IN(0,1), cr2=IN(0,2), cr3=IN(0,3);
    const float ci0=IN(511,0), ci1=IN(511,1), ci2=IN(511,2), ci3=IN(511,3);
    const float s=0.7071067811865475244f;
    OUT(0,(cr0+cr2)+(cr1+cr3)); OUT(1,(cr0+cr2)-(cr1+cr3));
    OUT(4,cr0-cr2); OUT(5,cr3-cr1);
    OUT(2,ci0+s*(ci1-ci3)); OUT(3,-ci2-s*(ci1+ci3));
    OUT(6,ci0-s*(ci1-ci3)); OUT(7,ci2-s*(ci1+ci3));
    return;
  }
  const uint rv = component == 0 ? 8 * k - 1 : 8 * k + 2 * component - 1;
  const uint iv = 8 * k + 2 * component;
  float r0=IN(rv,0), r1=IN(rv,1), r2=IN(rv,2), r3=IN(rv,3);
  float i0=IN(iv,0), i1=IN(iv,1), i2=IN(iv,2), i3=IN(iv,3);
  float tmp = r1 * COEF(1); r1 = r1 * COEF(0) - i1 * COEF(1); i1 = i1 * COEF(0) + tmp;
  tmp = r2 * COEF(3); r2 = r2 * COEF(2) - i2 * COEF(3); i2 = i2 * COEF(2) + tmp;
  tmp = r3 * COEF(5); r3 = r3 * COEF(4) - i3 * COEF(5); i3 = i3 * COEF(4) + tmp;
  const float sr0=r0+r2, dr0=r0-r2, sr1=r1+r3, dr1=r3-r1;
  const float si0=i0+i2, di0=i0-i2, si1=i1+i3, di1=i3-i1;
  OUT(0,sr0+sr1); OUT(1,si0+si1); OUT(2,dr0+di1); OUT(3,dr1-di0);
  OUT(4,dr0-di1); OUT(5,dr1+di0); OUT(6,sr0-sr1); OUT(7,si1-si0);
}

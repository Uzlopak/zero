// Derived from PFFFT radb4_ps, libsoxr 0.1.3-28-g88eeb1a.
// Copyright (c) 2013 Julien Pommier; FFTPACK copyright (c) 2004 UCAR.
// See src/qwen-asr/soxr_port/PFFFT-FFTPACK-NOTICE.
#pragma OPENCL FP_CONTRACT OFF
#define IN(v) input[base+(size_t)(v)*4+component]
#define OUT(v,x) output[base+(size_t)(v)*4+component]=(x)
__attribute__((intel_reqd_sub_group_size(8)))
kernel void asr_resample_radb4_general(global const float* input, global const float* twiddle,
                                        global float* output, uint blocks, uint pass) {
  const uint ido=pass==2?64:pass==3?16:pass==4?4:1;
  const uint groups=pass==2?2:pass==3?8:pass==4?32:128;
  const uint iw=pass==2?256:pass==3?448:pass==4?496:508;
  const uint kinds=ido==1?1:ido/2+1, per_block=groups*kinds*4;
  const size_t id=get_global_id(0); if(id >= (size_t)blocks*per_block) return;
  const size_t block=id/per_block,base=block*2048,coeff=block*512;
  uint lane=id%per_block; const uint component=lane%4; lane/=4;
  const uint kind=lane%kinds,k=lane/kinds,kk=k*ido;
  if(kind==0) {
    const float a=IN(4*kk),b=IN(4*kk+4*ido-1),c=IN(4*kk+2*ido),d=IN(4*kk+2*ido-1);
    const float tr3=2.f*d,tr2=a+b,tr1=a-b,tr4=2.f*c;
    OUT(kk,tr2+tr3); OUT(kk+256,tr2-tr3); OUT(kk+128,tr1-tr4); OUT(kk+384,tr1+tr4);
  } else if(kind==kinds-1) {
    const uint i0=4*kk+ido;
    const float c=IN(i0-1),d=IN(i0+2*ido-1),a=IN(i0),b=IN(i0+2*ido);
    const float tr1=c-d,tr2=c+d,ti1=b+a,ti2=b-a;
    OUT(ido-1+kk,tr2+tr2); OUT(ido-1+kk+128,-1.414213562373095f*(ti1-tr1));
    OUT(ido-1+kk+256,ti2+ti2); OUT(ido-1+kk+384,-1.414213562373095f*(ti1+tr1));
  } else {
    const uint i=kind*2, pc=4*kk;
    const float tr1=IN((pc+i)-1)-IN((pc+4*ido-i)-1),tr2=IN((pc+i)-1)+IN((pc+4*ido-i)-1);
    const float ti4=IN((pc+2*ido+i)-1)-IN((pc+2*ido-i)-1),tr3=IN((pc+2*ido+i)-1)+IN((pc+2*ido-i)-1);
    OUT(kk+i-1,tr2+tr3); float cr3=tr2-tr3;
    const float ti3=IN((pc+2*ido+i+1)-1)-IN((pc+2*ido-i+1)-1),tr4=IN((pc+2*ido+i+1)-1)+IN((pc+2*ido-i+1)-1);
    float cr2=tr1-tr4,cr4=tr1+tr4;
    const float ti1=IN((pc+i+1)-1)+IN((pc+4*ido-i+1)-1),ti2=IN((pc+i+1)-1)-IN((pc+4*ido-i+1)-1);
    OUT(kk+i,ti2+ti3); float ci3=ti2-ti3,ci2=ti1+ti4,ci4=ti1-ti4;
    const float wr1=twiddle[coeff+iw+i-2],wi1=twiddle[coeff+iw+i-1];
    const float wr2=twiddle[coeff+iw+ido+i-2],wi2=twiddle[coeff+iw+ido+i-1];
    const float wr3=twiddle[coeff+iw+2*ido+i-2],wi3=twiddle[coeff+iw+2*ido+i-1];
    float tmp=cr2*wi1; cr2=cr2*wr1-ci2*wi1; ci2=ci2*wr1+tmp;
    tmp=cr3*wi2; cr3=cr3*wr2-ci3*wi2; ci3=ci3*wr2+tmp;
    tmp=cr4*wi3; cr4=cr4*wr3-ci4*wi3; ci4=ci4*wr3+tmp;
    OUT(kk+i-1+128,cr2); OUT(kk+i+128,ci2);
    OUT(kk+i-1+256,cr3); OUT(kk+i+256,ci3);
    OUT(kk+i-1+384,cr4); OUT(kk+i+384,ci4);
  }
}

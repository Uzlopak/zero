// ze-options: -cl-intel-greater-than-4GB-buffer-required -cl-fp32-correctly-rounded-divide-sqrt
#pragma OPENCL EXTENSION cl_intel_subgroups : enable
#pragma OPENCL FP_CONTRACT OFF
inline float bf(ushort x) { return as_float((uint)x << 16); }
inline ushort tobf(float x) { uint u=as_uint(x); return (ushort)((u+0x7fffu+((u>>16)&1u))>>16); }
inline void merge(int na,float a,float v,int *n,float *m,float *s) {
  int count=*n+na;float c=count ? (float)na/(float)count : 0.0f;float d=a-*m;
  *m=fma(c,d,*m);*s+=fma(d*d*c,(float)*n,v);*n=count;
}
__attribute__((intel_reqd_sub_group_size(8),reqd_work_group_size(64,1,1)))
kernel void asr_encoder_norm(global const ushort* input,global const ushort* weight,global const ushort* bias,
                             global ushort* output,uint first) {
  uint row=get_group_id(0), tid=get_local_id(0);local float mv[2],means[8],vars[8];
  if(tid<8) {
    float ma[2]={0,0},va[2]={0,0};int counts[2]={0,0};
    for(int chunk=0;chunk<4;chunk++) {
      int len=chunk==3 ? 8 : 16;float m0=0,m1=0,v0=0,v1=0;
      for(int j=0;j<len;j++) {
        float x0=bf(input[(first+row)*896+(chunk*16+j)*16+tid]);
        float x1=bf(input[(first+row)*896+(chunk*16+j)*16+tid+8]);
        float c=1.0f/(float)(j+1),d0=x0-m0,d1=x1-m1;
        m0=fma(d0,c,m0);m1=fma(d1,c,m1);v0=fma(d0,x0-m0,v0);v1=fma(d1,x1-m1,v1);
      }
      merge(len,m0,v0,&counts[0],&ma[0],&va[0]);merge(len,m1,v1,&counts[0],&ma[0],&va[0]);
      if((chunk&1)==1) {merge(counts[0],ma[0],va[0],&counts[1],&ma[1],&va[1]);counts[0]=0;ma[0]=0;va[0]=0;}
    }
    means[tid]=ma[1];vars[tid]=va[1];
  }
  barrier(CLK_LOCAL_MEM_FENCE);
  if(tid==0) {
    int n=0;float m=0,v=0;
    for(int lane=0;lane<8;lane++) {int nn=n+112;float c=112.0f/(float)nn,d=means[lane]-m;m=fma(c,d,m);v+=vars[lane]+d*d*c*(float)n;n=nn;}
    mv[0]=m;mv[1]=1.0f/sqrt(v/896.0f+0.00001f);
  }
  barrier(CLK_LOCAL_MEM_FENCE);float mean=mv[0],inv=mv[1];
  for(uint c=tid;c<896;c+=64) {float x=bf(input[(first+row)*896+c]);float v=fma(x,inv,-inv*mean);output[row*896+c]=tobf(fma(v,bf(weight[c]),bf(bias[c])));}
}

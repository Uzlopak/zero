// ze-options: -cl-fp32-correctly-rounded-divide-sqrt
#pragma OPENCL FP_CONTRACT OFF
static ushort bf(float x) {
  uint u=as_uint(x);
  return (ushort)((u+0x7fffu+((u>>16)&1u))>>16);
}
static float fp(ushort x) { return as_float((uint)x<<16); }

// FP32 inverse frequencies of the pinned 128-wide, base-1e6 rotary embedding.
// The three interleaved axes [24,20,20] all use the same sequential position.
constant uint freq[64]={
  0x3f800000,0x3f4e4bad,0x3f263de0,0x3f05f6ef,0x3ed7e89b,0x3eadfcff,0x3e8c3504,0x3e61f835,
  0x3e361887,0x3e12bd91,0x3dec7fd6,0x3dbe94c6,0x3d99940d,0x3d778513,0x3d47763f,0x3d20bc1d,
  0x3d0186e3,0x3cd0c1a8,0x3ca8398b,0x3c879008,0x3c5a7bf2,0x3c301052,0x3c0de12d,0x3be4aa46,
  0x3bb8449c,0x3b947dae,0x3b6f520e,0x3b40dac5,0x3b1b690d,0x3afa78f0,0x3ac9d75c,0x3aa2a6f7,
  0x3a83126f,0x3a533f28,0x3a2a3b44,0x3a092e02,0x39dd1725,0x39b229fb,0x398f9272,0x39676492,
  0x393a7753,0x39164324,0x38f22ce2,0x38c327b5,0x389d43a4,0x387d75d4,0x384c3fbe,0x382497ab,
  0x3804a2b2,0x37d5c441,0x37ac431d,0x378ad0ed,0x375fba4f,0x37344a0e,0x371148e3,0x36ea2732,
  0x36bcb0c1,0x36980e02,0x36751070,0x36457bab,0x361f23e4,0x36003dec,0x35ceaf79,0x35a68e4c,
};
__attribute__((intel_reqd_sub_group_size(8),reqd_work_group_size(64,1,1)))
kernel void asr_decoder_norm(global const ushort* hidden,global const ushort* scale,global const ushort* kn,
 global ushort* temp,global ushort* work,global ushort* keys,uint first,uint heads) {
  uint row=get_group_id(0),h=get_group_id(1),i=get_local_id(0),pos=first+row;
  uint width=heads==1?1024:128;
  global const ushort* x=heads==1 ? hidden+pos*1024 : work+row*3072+h*128;
  local float part[64];
  // Pinned FP32 sum uses four interleaved vectors and 16-vector partials.
  float v=0;
  for(uint j=i%32+i/32*512;j<min((i/32+1)*512,width);j+=32) {
    float a=fp(x[j]);
    v+=a*a;
  }
  part[i]=v;
  barrier(CLK_LOCAL_MEM_FENCE);
  if(i==0) {
    float total=0;
    for(uint k=0;k<8;++k) {
      float lane=0;
      for(uint t=k;t<32;t+=8) lane+=part[t]+part[t+32];
      total+=lane;
    }
    part[0]=1.0f/sqrt(total/(float)width+1e-6f);
  }
  barrier(CLK_LOCAL_MEM_FENCE);
  float inv=part[0];
  if(heads==1) {
    for(uint j=i;j<1024;j+=64) temp[row*1024+j]=bf(fp(bf(fp(x[j])*inv))*fp(scale[j]));
  } else {
    global const ushort* w=h<16 ? scale : kn;
    float a=fp(bf(fp(bf(fp(x[i])*inv))*fp(w[i])));
    float b=fp(bf(fp(bf(fp(x[i+64])*inv))*fp(w[i+64])));
    float angle=as_float(freq[i])*(float)pos;
    float co=fp(bf(cos(angle))),si=fp(bf(sin(angle)));
    global ushort* dst=h<16 ? work+row*3072+h*128 : keys+pos*1024+(h-16)*128;
    dst[i]=bf(fp(bf(a*co))-fp(bf(b*si)));
    dst[i+64]=bf(fp(bf(b*co))+fp(bf(a*si)));
  }
}

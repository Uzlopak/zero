// ze-options:
#pragma OPENCL FP_CONTRACT OFF
static ushort bf(float x) {
  uint u=as_uint(x);
  return (ushort)((u+0x7fffu+((u>>16)&1u))>>16);
}
static float fp(ushort x) { return as_float((uint)x<<16); }
static void store(global ushort* work, global ushort* hidden, global ushort* values,
                  uint mode, uint pos, uint c, float value) {
  ushort b=bf(value);
  uint i=pos*1024+c;
  if(mode==0) {
    if(c>=3072) values[i-3072]=b;
    else work[c]=b;
  } else if(mode==2) work[c]=b;
  else hidden[i]=bf(fp(hidden[i])+fp(b));
}
static float reduce8(float8 v) {
  float4 a=v.lo+v.hi;
  float2 b=a.lo+a.hi;
  return b.x+b.y;
}
__attribute__((intel_reqd_sub_group_size(8),reqd_work_group_size(8,8,1)))
kernel void asr_decoder_linear_pair(global const uint* x, global const uint* y, global const uint* weights,
 global ushort* work0,global ushort* hidden0,global ushort* values0,uint pos0,
 global ushort* work1,global ushort* hidden1,global ushort* values1,uint pos1,uint mode) {
  uint c=get_global_id(0),part=get_local_id(1),lane=get_local_id(0);
  uint channels=mode==0?4096:mode==2?6144:1024;
  uint pairs=mode==1?1024:mode==3?1536:512;
  float8 a=0.f,b=0.f;
  for(uint k=part*4;k<pairs;k+=32) {
    uint4 p=vload4(0,x+k),q=vload4(0,y+k);
    #pragma unroll
    for(uint m=0;m<4;++m) {
      uint w=weights[((k/16)*channels+c/64*64)*16+(k%16+m)*64+c%64];
      float lo=fp((ushort)w),hi=as_float(w&0xffff0000u);
      a[2*m]=fma(fp((ushort)p[m]),lo,a[2*m]);
      a[2*m+1]=fma(as_float(p[m]&0xffff0000u),hi,a[2*m+1]);
      b[2*m]=fma(fp((ushort)q[m]),lo,b[2*m]);
      b[2*m+1]=fma(as_float(q[m]&0xffff0000u),hi,b[2*m+1]);
    }
  }
  // Each hardware SIMD8 lane owns one channel in both requests. Eight
  // adjacent words per stripe keep both SLM planes contiguous across banks.
  local float ax[8][8][8],by[8][8][8],sx[8][8],sy[8][8];
  #pragma unroll
  for(uint j=0;j<8;++j) {
    ax[part][j][lane]=a[j];
    by[part][j][lane]=b[j];
  }
  barrier(CLK_LOCAL_MEM_FENCE);
  #pragma unroll
  for(uint j=0;j<8;++j) {
    a[j]=ax[j][part][lane];
    b[j]=by[j][part][lane];
  }
  sx[part][lane]=reduce8(a);
  sy[part][lane]=reduce8(b);
  barrier(CLK_LOCAL_MEM_FENCE);
  if(!part) {
    #pragma unroll
    for(uint j=0;j<8;++j) {
      a[j]=sx[j][lane];
      b[j]=sy[j][lane];
    }
    store(work0,hidden0,values0,mode,pos0,c,reduce8(a));
    store(work1,hidden1,values1,mode,pos1,c,reduce8(b));
  }
}

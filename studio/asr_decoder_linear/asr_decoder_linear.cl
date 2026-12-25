// ze-options: -cl-intel-256-GRF-per-thread
#pragma OPENCL FP_CONTRACT OFF
static ushort bf(float x) {
  uint u=as_uint(x);
  return (ushort)((u+0x7fffu+((u>>16)&1u))>>16);
}
static float fp(ushort x) { return as_float((uint)x<<16); }
static void store(global ushort* work,global ushort* hidden,global ushort* values,
                  uint mode,uint first,uint r,uint c,float value) {
  ushort b=bf(value);
  uint i=(first+r)*1024+c;
  if(mode==0) {
    if(c>=3072) values[i-3072]=b;
    else work[r*3072+c]=b;
  } else if(mode==2) work[r*6144+c]=b;
  else hidden[i]=bf(fp(hidden[i])+fp(b));
}
__attribute__((intel_reqd_sub_group_size(8),reqd_work_group_size(8,8,1)))
kernel void asr_decoder_linear(global const uint* input,global const uint* weights,
 global ushort* work,global ushort* hidden,global ushort* values,uint first,uint rows,uint mode,uint step) {
 local float partial[8][8][8];
 uint c=get_global_id(0),part=get_local_id(1),lane=get_local_id(0);
 uint channels=mode==0?4096:mode==2?6144:1024;
 uint pairs=mode==1?1024:mode==3?1536:512;
 if(step) {
   float8 sum=0.f;
   for(uint k=part*4;k<pairs;k+=32) {
     uint4 x=vload4(0,input+k);
     #pragma unroll
     for(uint m=0;m<4;++m) {
       uint w=weights[((k/16)*channels+c/64*64)*16+(k%16+m)*64+c%64];
       sum[2*m]=fma(fp((ushort)x[m]),fp((ushort)w),sum[2*m]);
       sum[2*m+1]=fma(as_float(x[m]&0xffff0000u),as_float(w&0xffff0000u),sum[2*m+1]);
     }
   }
   // Each SIMD8 lane owns a consecutive output channel; eight-word SLM
   // strides keep the hardware SIMD8 accesses contiguous across banks.
   #pragma unroll
   for(uint j=0;j<8;++j) partial[part][j][lane]=sum[j];
   barrier(CLK_LOCAL_MEM_FENCE);
   float8 v;
   #pragma unroll
   for(uint j=0;j<8;++j) v[j]=partial[j][part][lane];
   float4 a=v.lo+v.hi; float2 b=a.lo+a.hi;
   barrier(CLK_LOCAL_MEM_FENCE); partial[0][part][lane]=b.x+b.y; barrier(CLK_LOCAL_MEM_FENCE);
   if(!part) {
     #pragma unroll
     for(uint j=0;j<8;++j) v[j]=partial[0][j][lane];
     a=v.lo+v.hi; b=a.lo+a.hi;
     store(work,hidden,values,mode,first,0,c,b.x+b.y);
   }
 } else {
   c=get_group_id(0)*64+part*8+lane;
   uint base=get_group_id(2)*16;
   float16 sum=0.f;
   // The reference accumulates up to 1024 channels before adding each partial.
   for(uint start=0;start<pairs;start+=512) {
    float16 partial_sum=0.f;
    for(uint k=start;k<min(start+512u,pairs);k+=16) {
      // All eight hardware lanes read adjacent channels and reuse each weight
      // across sixteen rows. The input load broadcasts 16 BF16 pairs per row.
      uint16 weights_tile;
      #pragma unroll
      for(uint t=0;t<16;++t) weights_tile[t]=weights[(k*channels+c/64*1024)+t*64+c%64];
      #pragma unroll
      for(uint j=0;j<16;++j) {
        uint16 values=vload16(0,input+min(base+j,rows-1)*pairs+k);
        #pragma unroll
        for(uint t=0;t<16;++t) {
          uint x=values[t], w=weights_tile[t];
          partial_sum[j]=fma(fp((ushort)x),fp((ushort)w),partial_sum[j]);
          partial_sum[j]=fma(as_float(x&0xffff0000u),as_float(w&0xffff0000u),partial_sum[j]);
        }
      }
    }
    sum+=partial_sum;
   }
   #pragma unroll
   for(uint j=0;j<16;++j) if(base+j<rows) {
     store(work,hidden,values,mode,first,base+j,c,sum[j]);
   }
 }
}

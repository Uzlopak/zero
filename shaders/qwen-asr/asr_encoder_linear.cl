// ze-options:
#pragma OPENCL FP_CONTRACT OFF
static ushort bf(float x) { uint u=as_uint(x); return (ushort)((u+0x7fffu+((u>>16)&1u))>>16); }
static float fp(ushort x) { return as_float((uint)x<<16); }
__attribute__((intel_reqd_sub_group_size(8),reqd_work_group_size(8,8,1)))
kernel void asr_encoder_linear(global const uint* input, global const uint* weights,
 global const ushort* bias, global const ushort* residual, global ushort* out,
 uint first, uint rows, uint residual_mode) {
 local float partial[8][8][8];
 uint c=get_global_id(0), part=get_local_id(1), lane=get_local_id(0);
 uint p=get_group_id(1), row=get_group_id(2)*8+part;
 if (rows==1) {
   float8 sum=0.f;
   for(uint k=part*4;k<448;k+=32) {
     uint4 x=vload4(0,input+k);
     #pragma unroll
     for(uint m=0;m<4;++m) {
       uint w=weights[(p*448+k+m)*896+c];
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
     ushort val=bf((b.x+b.y)+fp(bias[p*896+c]));
     out[(residual_mode?first*896:p*rows*896)+c]=residual_mode?bf(fp(val)+fp(residual[first*896+c])):val;
   }
 } else {
   c=get_group_id(0)*64+part*8+lane;
   uint base=get_group_id(2)*8;
   float8 sum=0.f;
   for(uint k=0;k<448;++k) {
     uint w=weights[(p*448+k)*896+c];
     float lo=fp((ushort)w), hi=as_float(w&0xffff0000u);
     #pragma unroll
     for(uint j=0;j<8;++j) {
       uint x=input[min(base+j,rows-1)*448+k];
       sum[j]=fma(fp((ushort)x),lo,sum[j]);
       sum[j]=fma(as_float(x&0xffff0000u),hi,sum[j]);
     }
   }
   #pragma unroll
   for(uint j=0;j<8;++j) if(base+j<rows) {
     ushort val=bf(sum[j]+fp(bias[p*896+c]));
     uint index=(residual_mode?(first+base+j):p*rows+base+j)*896+c;
     out[index]=residual_mode?bf(fp(val)+fp(residual[index])):val;
   }
 }
}

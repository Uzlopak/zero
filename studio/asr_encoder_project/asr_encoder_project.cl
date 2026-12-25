// ze-options:
#pragma OPENCL FP_CONTRACT OFF
static ushort bf(float x) {
  uint u=as_uint(x);
  return (ushort)((u+0x7fffu+((u>>16)&1u))>>16);
}
static float fp(ushort x) { return as_float((uint)x<<16); }
// Exact BF16 GELU table for the nonlinear interval, after the biased projection cast.
static ushort activate(float x, global const ushort* table) {
  ushort bits=bf(x);
  uint mag=bits&0x7fffu;
  if (mag<0x3b00u) return mag<0x100u ? 0 : bits-128;
  if (mag>=0x4100u) return bits>=0x8000u ? 0 : bits;
  return table[mag-0x3b00u+(bits>=0x8000u ? 1536u : 0u)];
}

// Mode 0 writes the three Q/K/V planes. Mode 1 adds a residual after
// rounding. Mode 2 applies GELU. Mode 3 writes 1024 decoder channels.
static void finish(global ushort* out, global const ushort* aux, uint idx, float value, uint mode) {
  ushort bits=bf(value);
  if(mode==1) bits=bf(fp(bits)+fp(aux[idx]));
  if(mode==2) bits=activate(value,aux);
  out[idx]=bits;
}

__attribute__((intel_reqd_sub_group_size(8),reqd_work_group_size(8,8,1)))
kernel void asr_encoder_project(global const uint* input, global const uint* weights,
 global const ushort* bias, global const ushort* aux, global ushort* out,
 uint first, uint rows, uint mode) {
 local float partial[8][8][8];
 uint c=get_global_id(0), part=get_local_id(1), lane=get_local_id(0);
 const uint pairs=448, channels=mode==3 ? 1024 : 896;
 const uint plane=get_group_id(1);
 weights+=plane*pairs*channels;
 bias+=plane*channels;
 const uint row_offset=first+plane*rows;
 if (rows==1) {
   float8 sum=0.f;
   for(uint k=part*4;k<pairs;k+=32) {
     uint4 x=vload4(0,input+k);
     #pragma unroll
     for(uint m=0;m<4;++m) {
       uint w=weights[(k+m)*channels+c];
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
     float value=(b.x+b.y)+fp(bias[c]);
     finish(out,aux,row_offset*channels+c,value,mode);
   }
 } else {
   c=get_group_id(0)*64+part*8+lane;
   uint base=get_group_id(2)*8;
   float8 sum=0.f;
   for(uint k=0;k<pairs;k+=16) {
     // All eight hardware lanes read adjacent channels and reuse each weight
     // across eight rows. The input load broadcasts 16 BF16 pairs per row.
      uint16 weights_tile;
      #pragma unroll
      for(uint t=0;t<16;++t) weights_tile[t]=weights[(k+t)*channels+c];
      #pragma unroll
      for(uint j=0;j<8;++j) {
        uint16 values=vload16(0,input+min(base+j,rows-1)*pairs+k);
        #pragma unroll
        for(uint t=0;t<16;++t) {
          uint x=values[t], w=weights_tile[t];
          sum[j]=fma(fp((ushort)x),fp((ushort)w),sum[j]);
          sum[j]=fma(as_float(x&0xffff0000u),as_float(w&0xffff0000u),sum[j]);
        }
      }
    }

   float offset=fp(bias[c]);
   #pragma unroll
   for(uint j=0;j<8;++j) if(base+j<rows) {
     float value=sum[j]+offset;
     finish(out,aux,(row_offset+base+j)*channels+c,value,mode);
   }
 }
}

// ze-options:
#pragma OPENCL FP_CONTRACT OFF
static ushort bf(float x) {
  uint u=as_uint(x);
  return (ushort)((u+0x7fffu+((u>>16)&1u))>>16);
}
static float fp(ushort x) { return as_float((uint)x<<16); }
// Exact BF16 GELU table for the nonlinear interval, after the convolution cast.
static ushort activate(float x, global const ushort* table) {
  ushort bits=bf(x);
  uint mag=bits&0x7fffu;
  if (mag<0x3b00u) return mag<0x100u ? 0 : bits-128;
  if (mag>=0x4100u) return bits>=0x8000u ? 0 : bits;
  return table[mag-0x3b00u+(bits>=0x8000u ? 1536u : 0u)];
}

__attribute__((intel_reqd_sub_group_size(8),reqd_work_group_size(48,1,1)))
kernel void asr_stem_conv_tile(global const uint* input, global const uint* weights,
                          global const ushort* bias, global const ushort* table,
                          global ushort* out, uint height, uint width) {
  uint c=get_group_id(0)*96+get_local_id(0), f=get_group_id(1)*8, t=get_group_id(2);
  float8 a=0.f,b=0.f;
  #pragma nounroll
  for (uint tap=0;tap<9;++tap) {
    uint x=2*t+tap%3-1;
    if (x>=width) continue;
    int y=2*(int)f+(int)(tap/3)-1;
    // The CPU reference accumulates tap, then input channel, then bias.
    // Each lane shares eight vertical positions and two output channels.
    #pragma nounroll
    for (uint k=0;k<240;k+=4) {
      uint4 pairs[8];
      #pragma unroll
      for (int j=0;j<8;++j) {
        int row=y+2*j;
        pairs[j]=vload4(0,input+(x*height+max(row,0))*240+k);
      }
      if (y<0) pairs[0]=(uint4)0;
      #pragma unroll
      for (uint m=0;m<4;++m) {
        uint offset=(tap*240+k+m)*480+c;
        uint p=weights[offset],q=weights[offset+48];
        float p0=fp((ushort)p),p1=as_float(p&0xffff0000u);
        float q0=fp((ushort)q),q1=as_float(q&0xffff0000u);
        #pragma unroll
        for (int j=0;j<8;++j) {
          uint pair=pairs[j][m];
          float l=fp((ushort)pair),h=as_float(pair&0xffff0000u);
          a[j]=fma(p0,l,a[j]); a[j]=fma(p1,h,a[j]);
          b[j]=fma(q0,l,b[j]); b[j]=fma(q1,h,b[j]);
        }
      }
    }
  }
  float ba=fp(bias[c]),bb=fp(bias[c+48]);
  #pragma unroll
  for (uint j=0;j<8;++j) {
    uint offset=height==64 ? (t*32+f+j)*480+c : t*7680+c*16+f+j;
    out[offset]=activate(a[j]+ba,table);
    out[offset+(height==64 ? 48 : 48*16)]=activate(b[j]+bb,table);
  }
}

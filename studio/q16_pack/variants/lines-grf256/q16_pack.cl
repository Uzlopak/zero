// ze-options:
// One SIMD8 subgroup packs a 32-channel block of an eight-token tile. Lane = channel % 8, so a row of the block is four
// registers in channel order. Each 256-byte plane holds eight token rows ready for a DPAS load; writing it in
// two 128-byte stores fills whole cache lines, which half lines per token did not: those were read from memory first.
// Grid (k / 512, m / 8). Rows from m to the end of the last tile are zero.
#pragma OPENCL EXTENSION cl_intel_subgroups : enable
#pragma OPENCL EXTENSION cl_intel_subgroups_char : enable
__attribute__((intel_reqd_sub_group_size(8),reqd_work_group_size(128,1,1)))
kernel void q16_pack(global const float* restrict x,global const float* restrict up,global uint* restrict words,
                     global const uint* step,uint m,uint k,uint flags) {
  const uint lane=get_sub_group_local_id(), blocks=k/32;
  const uint block=get_group_id(0)*16+get_sub_group_id(), first=get_group_id(1)*8;
  if (block>=blocks) return;
  global uchar* tile=(global uchar*)(words+m*blocks+(get_group_id(1)*blocks+block)*128);
  float scale=0.f;
  #pragma unroll
  for (uint part=0;part<2;++part) {
    char4 high[4]; uchar4 low[4];
    #pragma unroll
    for (uint i=0;i<4;++i) {
      const uint t=part*4+i, token=first+t, at=min(token,m-1)*k+block*32;
      float4 v=as_float4(intel_sub_group_block_read4((global const uint*)(x+at)));
      if (flags&2) {
        const float4 u=as_float4(intel_sub_group_block_read4((global const uint*)(up+at)));
        v=v*native_recip(1.f+native_exp2(v*-1.44269504f))*u;
      }
      if (token>=m) v=0.f;
      const float4 a=fabs(v);
      const float peak=sub_group_reduce_max(fmax(fmax(a.x,a.y),fmax(a.z,a.w)));
      const float inverse=peak>0?32767.f*native_recip(peak):0.f;
      if (lane==t) scale=peak*(1.f/32767.f);
      const int4 q=convert_int4_rte(v*inverse);
      high[i]=convert_char4(q>>8); low[i]=convert_uchar4(q&255);
    }
    intel_sub_group_block_write_uc16(tile+part*128,as_uchar16((char16)(high[0],high[1],high[2],high[3])));
    intel_sub_group_block_write_uc16(tile+256+part*128,(uchar16)(low[0],low[1],low[2],low[3]));
  }
  if (first+lane<m) words[block*m+first+lane]=as_uint(scale);
}

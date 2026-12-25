// ze-options:
// A native SIMD8 subgroup owns one 32-channel activation block of one
// 256-channel head. The slice indexes partials and gates locally. Both Q16
// planes and their scales use absolute token indices in the full prompt chunk.
#pragma OPENCL EXTENSION cl_intel_subgroups : enable
__attribute__((intel_reqd_sub_group_size(8),reqd_work_group_size(64,1,1)))
kernel void attn_merge_q16_compact(global const float* partials, global const float* qg,
                           global uint* words, uint m, uint heads, uint first, global const uint* dense) {
  // Read Z from the first indirect grid. A closed dense gate selects the
  // sparse kernel, which always writes 32 segments. Padded lanes repeat
  // the last available metadata pair and contribute zero mass.
  const uint segments=dense[2]?dense[2]:32;
  const uint lane=get_sub_group_local_id(), group=get_sub_group_id();
  const uint head=get_group_id(0), row=get_group_id(1), token=first+row;
  const uint q=row*heads+head, channel=32*group+4*lane;
  const uint base=q*segments*258, block=head*8+group, blocks=heads*8;
  const float4 gate=vload4(0,qg+q*512+256+channel);
  float peak[4],total[4];
  #pragma unroll
  for (uint j=0;j<4;++j) {
    const float2 pair=vload2(0,partials+base+min(j*8+lane,segments-1)*258+256);
    peak[j]=j*8+lane<segments?pair.x:-INFINITY;
    total[j]=j*8+lane<segments?pair.y:0.f;
  }
  const float best=sub_group_reduce_max(fmax(fmax(peak[0],peak[1]),fmax(peak[2],peak[3])));
  float sum=0.f;
  float4 merged=0.f;
  // Empty segments have zero mass. Omit whole empty groups and mask
  // individual holes without changing the order of either FMA chain.
  #pragma unroll
  for (uint j=0;j<4;++j) {
    if (sub_group_any(peak[j]!=-INFINITY)) {
      const float scale=native_exp2((peak[j]-best)*1.44269504f);
      #pragma unroll
      for (uint i=0;i<8;++i) {
        const float factor=sub_group_broadcast(scale,i);
        const bool empty=sub_group_broadcast(peak[j],i)==-INFINITY;
        const float4 part=vload4(0,partials+base+(empty?0:(j*8+i)*258+channel));
        sum=fma(sub_group_broadcast(total[j],i),factor,sum);
        merged=fma(empty?(float4)0.f:part,factor,merged);
      }
    }
  }
  const float4 v=merged*native_recip(sum)*native_recip(1.f+native_exp2(gate*-1.44269504f));
  const float4 a=fabs(v);
  const float maxval=sub_group_reduce_max(fmax(fmax(a.x,a.y),fmax(a.z,a.w)));
  const float inverse=maxval>0?32767.f*native_recip(maxval):0.f;
  if (!lane) words[block*m+token]=as_uint(maxval*(1.f/32767.f));
  const int4 code=convert_int4_rte(v*inverse);
  const uint at=m*blocks+((token/8)*blocks+block)*128+(token%8)*8;
  intel_sub_group_block_write(words+at,as_uint(convert_char4(code>>8)));
  intel_sub_group_block_write(words+at+64,as_uint(convert_uchar4(code&255)));
}

// ze-options:
// Prompt chunks have a multiple of eight rows. One native SIMD8 subgroup packs 4 rows of a 32-channel block. Each lane
// holds four adjacent channels. The two 256-byte planes each have eight consecutive token rows ready for a DPAS load.
// 4 rows fill whole cache lines of both planes; a half-written line would be read from memory first.
// Groups: ceil(m / 4 * k / 512).
#pragma OPENCL EXTENSION cl_intel_subgroups : enable
__attribute__((intel_reqd_sub_group_size(8),reqd_work_group_size(128,1,1)))
kernel void q16_pack(global const float4* restrict x,global const float4* restrict up,global uint* restrict words,
                     global const uint* step,uint m,uint k,uint flags) {
  const uint unit=get_global_id(0)/8, lane=get_sub_group_local_id(), blocks=k/32;
  const uint token=unit/blocks*4, block=unit%blocks;
  if (token>=m) return;
  uint4 high, low;
  float4 scale;
  #pragma unroll
  for (uint t=0;t<4;++t) {
    const uint from=(min(token+t,m-1)*blocks+block)*8+lane;
    float4 v=x[from];
    if (flags&2) v=v*native_recip(1.f+native_exp2(v*-1.44269504f))*up[from];
    if (token+t>=m) v=0.f;
    const float4 a=fabs(v);
    const float peak=sub_group_reduce_max(fmax(fmax(a.x,a.y),fmax(a.z,a.w)));
    const float inverse=peak>0?32767.f*native_recip(peak):0.f;
    scale[t]=peak*(1.f/32767.f);
    const int4 q=convert_int4_rte(v*inverse);
    high[t]=as_uint(convert_char4(q>>8)); low[t]=as_uint(convert_uchar4(q&255));
  }
  if (lane<4 && token+lane<m) words[block*m+token+lane]=as_uint(scale[lane]);
  const uint at=m*blocks+((token/8)*blocks+block)*128+(token%8)*8;
  intel_sub_group_block_write4(words+at,high);
  intel_sub_group_block_write4(words+at+64,low);
}

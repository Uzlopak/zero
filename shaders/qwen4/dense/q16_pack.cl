// ze-options:
// Prompt chunks have a multiple of eight live tokens. One native SIMD8 subgroup
// handles a 32-channel block. Each lane holds four adjacent channels. The two
// 256-byte planes each have eight consecutive token rows ready for a DPAS load.
// The step argument keeps the same dispatch interface as q8_pack.
#pragma OPENCL EXTENSION cl_intel_subgroups : enable
__attribute__((intel_reqd_sub_group_size(8),reqd_work_group_size(128,1,1)))
kernel void q16_pack(global const float4* x,global const float4* up,global uint* words,
                     global const uint* step,uint m,uint k,uint flags) {
  const uint unit=get_global_id(0)/8, lane=get_sub_group_local_id(), blocks=k/32;
  const uint token=unit/blocks, block=unit%blocks;
  if (token>=m) return;
  float4 v=x[unit*8+lane];
  if (flags&2) v=v*native_recip(1.f+native_exp2(v*-1.44269504f))*up[unit*8+lane];
  const float4 a=fabs(v);
  const float peak=sub_group_reduce_max(fmax(fmax(a.x,a.y),fmax(a.z,a.w)));
  const float inverse=peak>0?32767.f*native_recip(peak):0.f;
  if (!lane) words[block*m+token]=as_uint(peak*(1.f/32767.f));
  const int4 q=convert_int4_rte(v*inverse);
  const uint at=m*blocks+((token/8)*blocks+block)*128+(token%8)*8;
  intel_sub_group_block_write(words+at,as_uint(convert_char4(q>>8)));
  intel_sub_group_block_write(words+at+64,as_uint(convert_uchar4(q&255)));
}

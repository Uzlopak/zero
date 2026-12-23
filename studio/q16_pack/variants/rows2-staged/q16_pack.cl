// ze-options:
// Prompt chunks have a multiple of eight rows. One native SIMD8 subgroup packs two rows of a 32-channel block. Each lane
// holds four adjacent channels. The two 256-byte planes each have eight consecutive token rows ready for a DPAS load.
// Two rows fill whole cache lines of both planes; a half-written line would be read from memory first. Both rows
// go through each stage together, so that neither waits for the other's math. Groups: ceil(m / 2 * k / 512).
#pragma OPENCL EXTENSION cl_intel_subgroups : enable
__attribute__((intel_reqd_sub_group_size(8),reqd_work_group_size(128,1,1)))
kernel void q16_pack(global const float4* restrict x,global const float4* restrict up,global uint* restrict words,
                     global const uint* step,uint m,uint k,uint flags) {
  const uint unit=get_global_id(0)/8, lane=get_sub_group_local_id(), blocks=k/32;
  const uint token=unit/blocks*2, block=unit%blocks;
  if (token>=m) return;
  const uint a=(token*blocks+block)*8+lane, b=(min(token+1,m-1)*blocks+block)*8+lane;
  float4 v=x[a], w=x[b];
  if (flags&2) {
    const float4 uv=up[a], uw=up[b];
    const float4 ev=native_exp2(v*-1.44269504f), ew=native_exp2(w*-1.44269504f);
    const float4 rv=native_recip(1.f+ev), rw=native_recip(1.f+ew);
    v=v*rv*uv; w=w*rw*uw;
  }
  if (token+1>=m) w=0.f;
  const float4 av=fabs(v), aw=fabs(w);
  const float mv=fmax(fmax(av.x,av.y),fmax(av.z,av.w)), mw=fmax(fmax(aw.x,aw.y),fmax(aw.z,aw.w));
  const float pv=sub_group_reduce_max(mv), pw=sub_group_reduce_max(mw);
  const float iv=select(0.f,32767.f*native_recip(pv),pv>0), iw=select(0.f,32767.f*native_recip(pw),pw>0);
  if (lane<2 && token+lane<m) words[block*m+token+lane]=as_uint((lane?pw:pv)*(1.f/32767.f));
  const int4 qv=convert_int4_rte(v*iv), qw=convert_int4_rte(w*iw);
  const uint at=m*blocks+((token/8)*blocks+block)*128+(token%8)*8;
  intel_sub_group_block_write2(words+at,(uint2)(as_uint(convert_char4(qv>>8)),as_uint(convert_char4(qw>>8))));
  intel_sub_group_block_write2(words+at+64,(uint2)(as_uint(convert_uchar4(qv&255)),as_uint(convert_uchar4(qw&255))));
}

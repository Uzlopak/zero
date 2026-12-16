// ze-options:
// One native SIMD8 subgroup per 128-channel head. Lane l owns four
// consecutive channels in each 32-channel block for the Q16 tile stores.
#pragma OPENCL EXTENSION cl_intel_subgroups : enable
#pragma OPENCL FP_CONTRACT OFF
__attribute__((intel_reqd_sub_group_size(8),reqd_work_group_size(128,1,1)))
kernel void gdn_out_q16(global const float4* x, global const float4* w, global const float4* z,
                        global uint* words, global const uint* step, uint heads) {
  const uint token=get_group_id(1), head=16*get_group_id(0)+get_sub_group_id();
  const uint m=step[1], lane=get_sub_group_local_id();
  if (head>=heads || token>=m) return;
  const uint at=(token*heads+head)*32+lane;
  float4 v[4],gate[4],weight[4];
  float sum=0.f;
  #pragma unroll
  for (uint j=0;j<4;++j) {
    v[j]=x[at+8*j];
    weight[j]=w[lane+8*j];
    gate[j]=native_recip(1.f+native_exp2(z[at+8*j]*-1.44269504f));
    // Keep the original pairwise reduction of each 16 channels, then
    // accumulate the eight partial sums in channel order.
    const float4 q=v[j]*v[j];
    const float a=(q.x+q.y)+(q.z+q.w);
    sum+=(sub_group_broadcast(a,0)+sub_group_broadcast(a,1))+(sub_group_broadcast(a,2)+sub_group_broadcast(a,3));
    sum+=(sub_group_broadcast(a,4)+sub_group_broadcast(a,5))+(sub_group_broadcast(a,6)+sub_group_broadcast(a,7));
  }
  const float scale=native_rsqrt(fma(sum,0.0078125f,as_float(step[2])));
  const uint blocks=heads*4;
  #pragma unroll
  for (uint j=0;j<4;++j) {
    const uint block=head*4+j;
    const float4 y=v[j]*scale*weight[j]*gate[j];
    const float4 a=fabs(y);
    const float peak=sub_group_reduce_max(fmax(fmax(a.x,a.y),fmax(a.z,a.w)));
    const float inverse=peak>0?32767.f*native_recip(peak):0.f;
    if (!lane) words[block*m+token]=as_uint(peak*(1.f/32767.f));
    const int4 code=convert_int4_rte(y*inverse);
    const uint dest=m*blocks+((token/8)*blocks+block)*128+(token%8)*8;
    intel_sub_group_block_write(words+dest,as_uint(convert_char4(code>>8)));
    intel_sub_group_block_write(words+dest+64,as_uint(convert_uchar4(code&255)));
  }
}

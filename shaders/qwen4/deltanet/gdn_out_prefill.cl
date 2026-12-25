// ze-options:
// gdn_out_q16 for prompts of 40 tokens and more; below that one token a thread is faster.
// One native SIMD8 subgroup per 128-channel head and two tokens. Lane l owns four
// consecutive channels in each 32-channel block for the Q16 tile stores. Two rows fill
// whole cache lines; a half-written line would be read from memory first.
// Grid ((heads + 15) / 16, (tokens + 1) / 2).
#pragma OPENCL EXTENSION cl_intel_subgroups : enable
#pragma OPENCL FP_CONTRACT OFF
__attribute__((intel_reqd_sub_group_size(8),reqd_work_group_size(128,1,1)))
kernel void gdn_out_prefill(global const float4* restrict x, global const float4* restrict w, global const float4* restrict z,
                        global uint* restrict words, global const uint* step, uint heads) {
  const uint token=2*get_group_id(1), head=16*get_group_id(0)+get_sub_group_id();
  const uint m=step[1], lane=get_sub_group_local_id();
  if (head>=heads || token>=m) return;
  // An odd last row stands in for the missing second one, whose words become zero.
  const uint at[2]={(token*heads+head)*32+lane,(min(token+1,m-1)*heads+head)*32+lane};
  float4 v[2][4],weight[4];
  float scale[2];
  #pragma unroll
  for (uint j=0;j<4;++j) weight[j]=w[lane+8*j];
  #pragma unroll
  for (uint t=0;t<2;++t) {
    #pragma unroll
    for (uint j=0;j<4;++j) v[t][j]=x[at[t]+8*j];
  }
  #pragma unroll
  for (uint t=0;t<2;++t) {
    float sum=0.f;
    #pragma unroll
    for (uint j=0;j<4;++j) {
      // Keep the original pairwise reduction of each 16 channels, then
      // accumulate the eight partial sums in channel order.
      const float4 q=v[t][j]*v[t][j];
      const float a=(q.x+q.y)+(q.z+q.w);
      sum+=(sub_group_broadcast(a,0)+sub_group_broadcast(a,1))+(sub_group_broadcast(a,2)+sub_group_broadcast(a,3));
      sum+=(sub_group_broadcast(a,4)+sub_group_broadcast(a,5))+(sub_group_broadcast(a,6)+sub_group_broadcast(a,7));
    }
    scale[t]=native_rsqrt(fma(sum,0.0078125f,as_float(step[2])));
  }
  const uint blocks=heads*4;
  const bool pair=token+1<m;
  
  #pragma unroll
  for (uint j=0;j<4;++j) {
    const uint block=head*4+j;
    float peak[2]; uint2 high,low; float4 y[2];
    #pragma unroll
    for (uint t=0;t<2;++t) {
      const float4 gate=native_recip(1.f+native_exp2(z[at[t]+8*j]*-1.44269504f));
      y[t]=v[t][j]*scale[t]*weight[j]*gate;
      if (t && !pair) y[t]=0.f;
      const float4 a=fabs(y[t]);
      peak[t]=sub_group_reduce_max(fmax(fmax(a.x,a.y),fmax(a.z,a.w)));
    }
    #pragma unroll
    for (uint t=0;t<2;++t) {
      const float inverse=select(0.f,32767.f*native_recip(peak[t]),peak[t]>0);
      const int4 code=convert_int4_rte(y[t]*inverse);
      high[t]=as_uint(convert_char4(code>>8)); low[t]=as_uint(convert_uchar4(code&255));
    }
    if (lane<(pair?2u:1u)) words[block*m+token+lane]=as_uint((lane?peak[1]:peak[0])*(1.f/32767.f));
    const uint dest=m*blocks+((token/8)*blocks+block)*128+(token%8)*8;
    intel_sub_group_block_write2(words+dest,high);
    intel_sub_group_block_write2(words+dest+64,low);
  }
}

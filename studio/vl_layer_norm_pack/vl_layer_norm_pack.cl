// ze-options: -cl-mad-enable
#pragma OPENCL EXTENSION cl_khr_fp16 : enable
#pragma OPENCL EXTENSION cl_intel_subgroups : enable
// The mtmd reduction is logical subgroup 16: two native SIMD8 subgroups first
// exchange their opposite halves in SLM, then apply XOR 4, 2, 1 locally.
__attribute__((intel_reqd_sub_group_size(8), reqd_work_group_size(1024,1,1)))
kernel void vl_layer_norm_pack(global const float* input, global const float* weight,
                                 global const float* bias, global half* output) {
  const uint row=get_group_id(0), tid=get_local_id(0), lane=tid&15;
  local float2 lanes[1024], subgroups[64];
  float sum=0.0f, sq=0.0f;
  for (uint c=tid;c<1152;c+=1024) { float x=input[row*1152+c]; sum+=x; sq=fma(x,x,sq); }
  lanes[tid]=(float2)(sum,sq);
  barrier(CLK_LOCAL_MEM_FENCE);
  float2 opposite=lanes[tid^8]; sum+=opposite.x; sq+=opposite.y;
  for (uint m=4;m;m>>=1) { sum+=intel_sub_group_shuffle_xor(sum,m); sq+=intel_sub_group_shuffle_xor(sq,m); }
  if (lane==0) subgroups[tid/16]=(float2)(sum,sq);
  barrier(CLK_LOCAL_MEM_FENCE);
  sum=0.0f; sq=0.0f;
  for (uint i=0;i<4;++i) { float2 z=subgroups[lane+i*16]; sum+=z.x; sq+=z.y; }
  lanes[tid]=(float2)(sum,sq);
  barrier(CLK_LOCAL_MEM_FENCE);
  opposite=lanes[tid^8]; sum+=opposite.x; sq+=opposite.y;
  for (uint m=4;m;m>>=1) { sum+=intel_sub_group_shuffle_xor(sum,m); sq+=intel_sub_group_shuffle_xor(sq,m); }
  const float mean=sum/1152.0f, var=sq/1152.0f-mean*mean, inv=rsqrt(var+0.000001f);
  for (uint c=tid;c<1152;c+=1024) { float v=(input[row*1152+c]-mean)*inv; volatile float scaled=v*weight[c]; output[row*1152+c]=convert_half_rte(scaled+bias[c]); }
}

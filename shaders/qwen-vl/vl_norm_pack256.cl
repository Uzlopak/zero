// ze-options: -cl-mad-enable
#pragma OPENCL EXTENSION cl_khr_fp16 : enable
#pragma OPENCL EXTENSION cl_intel_subgroups : enable
#pragma OPENCL FP_CONTRACT OFF

// One hardware SIMD8 lane owns both halves of a logical 16-lane reduction.
// Keep mtmd's XOR 8,4,2,1 order, including the initial 1024-channel stride.
inline float2 reduce8(float2 v) {
  #pragma unroll
  for (uint m=4;m;m>>=1) {
    v.x+=intel_sub_group_shuffle_xor(v.x,m);
    v.y+=intel_sub_group_shuffle_xor(v.y,m);
  }
  return v;
}
__attribute__((intel_reqd_sub_group_size(8),reqd_work_group_size(256,1,1)))
kernel void vl_norm_pack256(global const float* input,global const float* weight,
                            global const float* bias,global half* output) {
  const uint row=get_group_id(0), tid=get_local_id(0), lane=tid%8;
  local float2 partial[64];
  #pragma unroll
  for (uint i=0;i<2;++i) {
    uint group=tid/8+i*32, c=group*16+lane;
    float a=input[row*1152+c], b=input[row*1152+c+8], aa=a*a, bb=b*b;
    if (group<8) {
      float u=input[row*1152+c+1024], v=input[row*1152+c+1032];
      a+=u; b+=v; aa=fma(u,u,aa); bb=fma(v,v,bb);
    }
    float2 s=reduce8((float2)(a+b,aa+bb));
    if (lane==0) partial[group]=s;
  }
  barrier(CLK_LOCAL_MEM_FENCE);
  float2 a=0.0f,b=0.0f;
  #pragma unroll
  for (uint i=0;i<4;++i) {
    a+=partial[lane+i*16];
    b+=partial[lane+8+i*16];
  }
  float2 s=reduce8(a+b);
  const float mean=s.x/1152.0f,var=fma(s.y,1.0f/1152.0f,-(mean*mean)),inv=rsqrt(var+0.000001f);
  for (uint c=tid;c<1152;c+=256) {
    float v=fma(-s.x,1.0f/1152.0f,input[row*1152+c])*inv;
    float scaled=v*weight[c];
    output[row*1152+c]=convert_half_rte(scaled+bias[c]);
  }
}

// ze-options:
// Two independent query rows reuse each pooled key decode. Preserve the scalar c/head
// accumulation and subgroup reduction order, including selection and visibility boundaries.
// Lane l reads words l, l+8, l+16, l+24 in a SIMD8 block read: contiguous across lanes.
#pragma OPENCL EXTENSION cl_intel_subgroups : enable
#define HEADS 4
// qsa_keys_nvfp4 emits E4M3 values in FP32: their low 16 bits are zero.
// Pack the upper halves without rounding, then restore the identical FP32 bits.
uint2 pack_query(float4 x) {
  const uint4 bits=as_uint4(x);
  return (uint2)((bits.x>>16)|(bits.y&0xffff0000u),(bits.z>>16)|(bits.w&0xffff0000u));
}
float4 unpack_query(uint2 x) {
  return as_float4((uint4)(x.x<<16,x.x&0xffff0000u,x.y<<16,x.y&0xffff0000u));
}
float e4m3_value(uint byte) {
  const float value = as_float((byte & 0x7Fu) << 20) * 0x1p120f;
  return (byte & 0x7Fu) == 0x7Fu ? NAN : (byte & 0x80u ? -value : value);
}
float4 e4m3_value4(uint bytes) {
  return (float4)(e4m3_value(bytes), e4m3_value(bytes >> 8), e4m3_value(bytes >> 16), e4m3_value(bytes >> 24));
}
__attribute__((intel_reqd_sub_group_size(8), reqd_work_group_size(128, 1, 1)))
kernel void qsa_score_nvfp4_pair(global const float4* q, global const uint* pooled, global float* scores,
                              global const uint* steps, uint blocks, uint stride, uint tokens) {
  const uint token = get_group_id(2)*2, lane = get_sub_group_local_id();
  const uint raw0 = (steps[token*4]+1)/4;
  const uint raw1 = token+1 < tokens ? (steps[(token+1)*4]+1)/4 : 0;
  const uint visible0 = raw0 > blocks ? raw0 : 0, visible1 = raw1 > blocks ? raw1 : 0;
  if (!visible0 && !visible1) return;
  const uint groups=min((uint)get_num_groups(0),min(8u,max(1u,max(visible0,visible1)/2048u)));
  if (get_group_id(0)>=groups) return;
  uint2 query0[HEADS*4], query1[HEADS*4];
  #pragma unroll
  for (uint h=0;h<HEADS;++h)
    #pragma unroll
    for (uint c=0;c<4;++c) {
      query0[h*4+c] = pack_query(q[token*HEADS*32+h*32+c*8+lane]);
      query1[h*4+c] = visible1 ? pack_query(q[(token+1)*HEADS*32+h*32+c*8+lane]) : (uint2)(0u);
    }
  #pragma nounroll
  for (uint b=get_group_id(0)*16+get_sub_group_id(); b<max(visible0,visible1); b+=groups*16) {
    float part0[HEADS]={0.f,0.f,0.f,0.f}, part1[HEADS]={0.f,0.f,0.f,0.f};
    const uint4 bytes=intel_sub_group_block_read4(pooled+b*32);
    const float4 keys[4]={e4m3_value4(bytes.x),e4m3_value4(bytes.y),e4m3_value4(bytes.z),e4m3_value4(bytes.w)};
    #pragma unroll
    for (uint c=0;c<4;++c)
      #pragma unroll
      for (uint h=0;h<HEADS;++h) {
        part0[h] += dot(keys[c],unpack_query(query0[h*4+c]));
        part1[h] += dot(keys[c],unpack_query(query1[h*4+c]));
      }
    float score0=0.f,score1=0.f;
    #pragma unroll
    for (uint h=0;h<HEADS;++h) {
      score0 += fmax(sub_group_reduce_add(part0[h]),0.f);
      score1 += fmax(sub_group_reduce_add(part1[h]),0.f);
    }
    if (lane==0) {
      if (b<visible0) scores[token*stride+b]=score0;
      if (b<visible1) scores[(token+1)*stride+b]=score1;
    }
  }
}

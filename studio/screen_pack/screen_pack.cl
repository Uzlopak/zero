// ze-options:
// Each lane packs 32 channels of the single draft vector. The screen reads
// one FP32 scale per block, then two 4x4 byte tiles in DPAS order.
__attribute__((intel_reqd_sub_group_size(8)))
kernel void screen_pack(global const float4* x, global uint* words, uint blocks) {
  const uint block=get_global_id(0);
  if (block>=blocks) return;
  float4 values[8];
  float peak=0.f;
  #pragma unroll
  for (uint i=0;i<8;++i) {
    values[i]=x[block*8+i];
    const float4 a=fabs(values[i]);
    peak=fmax(peak,fmax(fmax(a.x,a.y),fmax(a.z,a.w)));
  }
  words[block]=as_uint(peak*(1.f/127.f));
  const float inverse=peak>0.f?127.f*native_recip(peak):0.f;
  #pragma unroll
  for (uint i=0;i<8;++i) {
    const uint h=i&4, c=i&3;
    const float4 column=(float4)(values[h][c],values[h+1][c],values[h+2][c],values[h+3][c]);
    words[blocks+block*8+i]=as_uint(convert_char4_rte(clamp(column*inverse,-127.f,127.f)));
  }
}

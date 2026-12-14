// Q5_K embedding over a token grid, copied into every residual stream.
// Blocks of 256 values are 176 bytes: d/dmin, twelve scale/min bytes,
// 32 bytes of fifth bits, then 128 bytes of low/high nibbles.
// Grid: (hidden/128, tokens, 1). Output is [token][stream][channel].
__attribute__((intel_reqd_sub_group_size(8), reqd_work_group_size(128, 1, 1)))
kernel void embed_q5k(global const uint* ids, global const uchar* table, global float* y,
                            uint hidden, uint streams, uint vocab) {
  const uint token=get_group_id(1), i=get_global_id(0), row=ids[token];
  if (i>=hidden || row>=vocab || streams==0) return;
  global const uchar* block=table+((size_t)row*(hidden/256)+i/256)*176;
  const uint j=(i%256)/32, l=i%32;
  global const uchar* s=block+4;
  uint scale, minimum;
  if (j<4) {
    scale=s[j]&63u;
    minimum=s[j+4]&63u;
  } else {
    scale=(s[j+4]&15u)|((s[j-4]>>6)<<4);
    minimum=(s[j+4]>>4)|((s[j]>>6)<<4);
  }
  const uint byte=block[48+(j/2)*32+l];
  const uint q=((j&1)?byte>>4:byte&15u)|(((block[16+l]>>j)&1u)<<4);
  const float d=vload_half(0,(global const half*)block), dmin=vload_half(1,(global const half*)block);
  const float value=d*(float)scale*(float)q-dmin*(float)minimum;
  global float* out=y+(size_t)token*hidden*streams+i;
  #pragma nounroll
  for (uint stream=0;stream<streams;++stream,out+=hidden) *out=value;
}

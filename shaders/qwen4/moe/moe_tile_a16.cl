// ze-options:
// Reorder q16_pack's signed high and unsigned low bytes to match raw IQ4_XS
// nibble pairs. Within each plane a native SIMD8 subgroup writes eight
// consecutive words per entry. Word l holds channels 2l, 2l+16, 2l+1, 2l+17.
#pragma OPENCL EXTENSION cl_intel_subgroups : enable
uint interleave(uint x, uint lane) {
  const uchar4 a=as_uchar4(intel_sub_group_shuffle(x,lane/2));
  const uchar4 b=as_uchar4(intel_sub_group_shuffle(x,lane/2+4));
  return as_uint((lane&1)?(uchar4)(a.z,b.z,a.w,b.w):(uchar4)(a.x,b.x,a.y,b.y));
}
__attribute__((intel_reqd_sub_group_size(8), reqd_work_group_size(64, 1, 1)))
kernel void moe_tile_a16(global const uint* words, global const uint* counts, global const uint* order,
                         global const uint* starts, global uint* tiles, uint k, uint capacity, uint used) {
  const uint e=get_group_id(0), tile=get_group_id(1), lane=get_sub_group_local_id();
  const uint n=counts[e];
  if (tile*8>=n) return;
  // Repeat the last live entry in the tail. Each tile has 128 operand words
  // per block followed by a contiguous strip of eight FP32 scales per block.
  const uint tok=order[e*capacity+min(tile*8+lane,n-1)]/used;
  const uint blocks=k/32;
  global uint* out=tiles+(starts[e]/8+tile)*blocks*136;
  const uint row=capacity*blocks+tok/8*blocks*128+tok%8*8;
  for (uint g=get_sub_group_id();g<blocks;g+=8) {
    uint hi[8],lo[8];
    #pragma unroll
    for (uint i=0;i<8;i++) {
      global const uint* p=words+intel_sub_group_shuffle(row,i)+g*128;
      hi[i]=interleave(intel_sub_group_block_read(p),lane);
      lo[i]=interleave(intel_sub_group_block_read(p+64),lane);
    }
    out[blocks*128+g*8+lane]=words[g*capacity+tok];
    intel_sub_group_block_write8(out+g*128,vload8(0,hi));
    intel_sub_group_block_write8(out+g*128+64,vload8(0,lo));
  }
}

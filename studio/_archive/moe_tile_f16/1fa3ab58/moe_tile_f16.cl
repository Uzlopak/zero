#pragma OPENCL EXTENSION cl_intel_subgroups : enable
uint interleave(uint x,uint lane){
  const uchar4 a=as_uchar4(intel_sub_group_shuffle(x,lane/2));
  const uchar4 b=as_uchar4(intel_sub_group_shuffle(x,lane/2+4));
  return as_uint((lane&1)?(uchar4)(a.z,b.z,a.w,b.w):(uchar4)(a.x,b.x,a.y,b.y));
}
__attribute__((intel_reqd_sub_group_size(8), reqd_work_group_size(64, 1, 1)))
kernel void moe_tile_f16(global const uint* words, global const uint* up, global const uint* counts,
                         global const uint* order, global const uint* starts, global uint* tiles,
                         uint k, uint capacity, uint divisor, uint swiglu) {
  const uint slot=counts[256+get_group_id(0)];
  const uint e=slot&255,tile=((slot>>11)&255)+get_group_id(1),lane=get_sub_group_local_id();
  const uint n=slot>>19;
  if(tile*8>=n)return;
  const uint tok=order[e*capacity+min(tile*8+lane,n-1)]/divisor;
  const uint blocks=k/32;
  global uint* out=tiles+(starts[e]/8+tile)*blocks*136;
  const uint row=capacity*blocks+tok/8*blocks*128+tok%8*8;
  for(uint g=get_sub_group_id();g<blocks;g+=8){
    uint hi[8],lo[8];
    #pragma unroll
    for(uint i=0;i<8;i++){
      global const uint* p=words+intel_sub_group_shuffle(row,i)+g*128;
      hi[i]=interleave(intel_sub_group_block_read(p),lane);
      lo[i]=interleave(intel_sub_group_block_read(p+64),lane);
    }
    out[blocks*128+g*8+lane]=words[g*capacity+tok];
    intel_sub_group_block_write8(out+g*128,vload8(0,hi));
    intel_sub_group_block_write8(out+g*128+64,vload8(0,lo));
  }
}

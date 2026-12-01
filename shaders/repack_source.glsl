// Source offsets are bytes; every source read is an aligned uint32 load.
// Q8's 34-byte records alternate between the low and high half of a word.
layout(set=0,binding=0,std430) readonly buffer Source { uint source[]; };
layout(set=0,binding=1,std430) writeonly buffer Destination { uint destination[]; };
// Host ABI: {source byte offset, destination word/Q8-block offset, rows,
// K64 blocks, experts, gate flag, total dense Q8 blocks, output word count}.
// XMX records are expert-major; Gate rows precede Up rows within each expert.
layout(set=0,binding=3,std430) readonly buffer Parameters { uint p[]; };
uint halfword(uint byte_offset) {
  uint address=p[0]+byte_offset;
  return (source[address/4] >> ((address&2u)*8u))&65535u;
}
uint word(uint byte_offset) { return halfword(byte_offset)|(halfword(byte_offset+2)<<16); }
uint invocation() {
  return (gl_WorkGroupID.y*gl_NumWorkGroups.x+gl_WorkGroupID.x)*128u+gl_LocalInvocationIndex;
}
uint row_index(uint tile, uint column) {
  uint tile_rows=p[5]!=0 ? 4u : 8u;
  uint expert=tile/(p[2]/tile_rows*p[3]);
  uint row_tile=(tile/p[3])%(p[2]/tile_rows);
  return expert*p[2]*(p[5]!=0 ? 2u : 1u)+row_tile*tile_rows+
      column%tile_rows+(column/tile_rows)*p[2];
}

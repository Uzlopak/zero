// ze-options:
#pragma OPENCL EXTENSION cl_khr_fp16 : enable
__attribute__((intel_reqd_sub_group_size(8),reqd_work_group_size(128,1,1)))
kernel void vl_attention_interleave_nr(global const float* qkv,global uint* packed,uint rows,uint kwords) {
  uint i=get_global_id(0), kgroups=((rows+127)/128)*16, vgroups=((rows+127)/128)*8;
  uint vwords=16*vgroups*576;
  if(i<kwords) {
    uint lane=i%8, pair=(i/8)%40, group=(i/320)%kgroups, head=i/(320*kgroups);
    uint row=group*8+lane, c=pair*2; float2 k=(float2)(0.0f);
    if(row<rows && c<72) k=vload2(0,qkv+row*3456+1152+head*72+c);
    packed[i]=as_uint(convert_half2_rte(k));
  } else if(i<kwords+vwords) {
    uint j=i-kwords, lane=j%8, pair=(j/8)%8, channel=(j/64)%9;
    uint group=(j/576)%vgroups, head=j/(576*vgroups), row=group*16+pair*2, c=channel*8+lane;
    float a=0.0f,b=0.0f;
    if(row<rows) a=qkv[row*3456+2304+head*72+c];
    if(row+1<rows) b=qkv[(row+1)*3456+2304+head*72+c];
    packed[i]=as_uint(convert_half2_rte((float2)(a,b)));
  }
}

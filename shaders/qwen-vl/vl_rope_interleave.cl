// ze-options: -cl-mad-enable
#pragma OPENCL EXTENSION cl_khr_fp16 : enable
// Rotate Q in place and send rotated K directly to the XMX key layout.
// K has 40 words per row, V has 36. Padded rows and channels are zero.
__attribute__((intel_reqd_sub_group_size(8),reqd_work_group_size(128,1,1)))
kernel void vl_rope_interleave(global float* qkv,global uint* packed,uint rows,
                               uint kwords,uint grid_w,float theta_scale) {
  const uint id=get_global_id(0), padded=(rows+127)&~127u;
  if(id<kwords) {
    const uint pair=id%40, head=(id/40)%16, row=id/640;
    const uint base=(head*(padded/8)+row/8)*320+row%8;
    if(pair>=36) {
      packed[base+pair*8]=0;
      return;
    }
    float a=0.0f,b=0.0f;
    if(row<rows) {
      const uint tile=row/4,y=(tile/grid_w)*2+(row%4)/2,x=(tile%grid_w)*2+row%2;
      const uint coord=pair<18?y:x, freq=pair%18;
      const float theta=(float)coord*pow(theta_scale,(float)freq), c=cos(theta),s=sin(theta);
      const uint i=row*3456+head*72+pair;
      const float qa=qkv[i],qb=qkv[i+36],ka=qkv[i+1152],kb=qkv[i+1188];
      qkv[i]=qa*c-qb*s; qkv[i+36]=qa*s+qb*c;
      a=ka*c-kb*s; b=ka*s+kb*c;
    }
    // Channel / 2 selects the word, channel & 1 its FP16 half. Each
    // SIMD8 block read later takes the same pair from eight adjacent rows.
    global half* dst=(global half*)packed+2*(base+(pair/2)*8)+(pair&1);
    dst[0]=convert_half_rte(a);
    dst[18*8*2]=convert_half_rte(b);
  } else {
    const uint j=id-kwords, lane=j%8, pair=(j/8)%8, channel=(j/64)%9;
    const uint group=(j/576)%(padded/16), head=j/(576*(padded/16)), row=group*16+pair*2;
    const uint i=row*3456+2304+head*72+channel*8+lane;
    float a=0.0f,b=0.0f;
    if(row<rows) { a=qkv[i]; b=qkv[i+3456]; }
    packed[id]=as_uint(convert_half2_rte((float2)(a,b)));
  }
}

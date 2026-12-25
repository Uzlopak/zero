// ze-options:
// Sparse attention of a prompt slice over NVFP4 keys and values, from query to gated Q16 tiles: the scores of all selected keys first, so
// that the highest peak is known before the first value is added and the runs never store their sums. Same order of additions, and so the
// same bits, as attn_qsa_nvfp4 with 32 runs followed by attn_merge_q16_compact. A group is one token and one key head. For the keys a
// subgroup takes whole chunks of 64 and four of the eight heads, for the values sixteen of the 256 channels and all heads.
// cells (qsa_select, `width` dwords a token): the count, at most 2,051, then the positions. weights: 67,584 bytes a group.
#pragma OPENCL EXTENSION cl_intel_subgroups : enable
#pragma OPENCL EXTENSION cl_khr_fp16 : enable
#define K 1.44269504f
// E2M1 code (sign, two exponent bits, one mantissa bit) and E4M3 scale byte (127 is NaN).
float code(uint n) { return as_float(((n<<22)|(n<<28))&0x81C00000u)*0x1p126f; }
float scale(uint b) { return b==127?NAN:b>7?as_float((b<<20)+0x3C000000u):b*0x1p-9f; }
__attribute__((intel_reqd_sub_group_size(8),reqd_work_group_size(128,1,1)))
kernel void attn_qsa_prefill_nvfp4(global const float* q, global const float* qg, global const uint* keys, global const uint* values,
    global const uint* cells, global float* weights, global uint* words, uint width, uint kv_heads, uint m, uint first) {
  local float table[33][3][8], maxima[16][8];  // a chunk's decay before it, peak and total (-inf and 0 while its run goes on)
  const uint lane=get_sub_group_local_id(), thread=get_sub_group_id(), half_=thread&1, kv=get_group_id(0), row=get_group_id(1);
  const uint count=cells[row*width], chunks=(count+63)/64, unit=row*kv_heads+kv;
  const bool twos=chunks>32;  // two chunks a run
  global const uint* list=cells+row*width+1;
  global float* mine=weights+unit*16896;
  for (uint pair=thread/2;pair*2<chunks;pair+=8) {
    float peak[4]={-INFINITY,-INFINITY,-INFINITY,-INFINITY}, total[4]={0,0,0,0};
    for (uint chunk=pair*2;chunk<min(pair*2+2,chunks);++chunk) {
      const uint here=min(64u,count-chunk*64);
      if (!twos) for (uint h=0;h<4;++h) { peak[h]=-INFINITY; total[h]=0; }
      float w[4][8];
      for (uint h=0;h<4;++h) for (uint i=0;i<8;++i) w[h][i]=-INFINITY;
      for (uint key=0;key<here;++key) {
        global const uchar* k=(global const uchar*)keys+(list[chunk*64+key]*kv_heads+kv)*144;
        float s[4]={0,0,0,0};
        for (uint j=0;j<8;++j) {
          const uint at=16*lane+2*j, low=k[at], high=k[at+1];
          const float4 b=(float4)(code(low&15),code(low>>4),code(high&15),code(high>>4))*scale(k[128+2*lane+j/4]);
          for (uint h=0;h<4;++h) {
            const float4 a=vload4(j,q+(unit*8+half_*4+h)*256+lane*32);
            const float dot4=fma(a.x,b.x,fma(a.y,b.y,fma(a.z,b.z,a.w*b.w)));
            s[h]=j?s[h]+dot4:dot4;
          }
        }
        for (uint h=0;h<4;++h) {
          const float all=sub_group_reduce_add(s[h])*0.0625f;
          if (key%8==lane) w[h][key/8]=all;
        }
      }
      const bool on=twos && chunk%2==0 && chunk+1<chunks;
      for (uint h=0;h<4;++h) {
        float top=-INFINITY, sum=0;
        for (uint i=0;i<8;++i) top=fmax(top,w[h][i]);
        top=fmax(peak[h],sub_group_reduce_max(top));
        for (uint i=0;i<8;++i) {
          const float x=native_exp2((w[h][i]-top)*K);
          sum+=x;
          mine[(chunk*8+half_*4+h)*64+i*8+lane]=x;
        }
        const float decay=native_exp2((peak[h]-top)*K);
        total[h]=fma(decay,total[h],sub_group_reduce_add(sum));
        peak[h]=top;
        if (!lane) {
          table[chunk][0][half_*4+h]=decay;
          table[chunk][1][half_*4+h]=on?-INFINITY:top;
          table[chunk][2][half_*4+h]=on?0:total[h];
        }
      }
    }
  }
  barrier(CLK_LOCAL_MEM_FENCE|CLK_GLOBAL_MEM_FENCE);
  float best=-INFINITY, mass=0;  // lane = head
  for (uint chunk=0;chunk<chunks;++chunk) best=fmax(best,table[chunk][1][lane]);
  for (uint chunk=0;chunk<chunks;++chunk) mass=fma(table[chunk][2][lane],native_exp2((table[chunk][1][lane]-best)*K),mass);
  float2 sum[8], merged[8];
  for (uint h=0;h<8;++h) sum[h]=merged[h]=0;
  for (uint chunk=0;chunk<chunks;++chunk) {
    const uint here=min(64u,count-chunk*64);
    const float factors=native_exp2((table[chunk][1][lane]-best)*K);
    for (uint h=0;h<8;++h) sum[h]*=table[chunk][0][h];
    for (uint key=0;key<here;++key) {
      global const uchar* v=(global const uchar*)values+(list[chunk*64+key]*kv_heads+kv)*144;
      const uint byte=v[thread*8+lane];
      const float2 x=(float2)(code(byte&15),code(byte>>4))*scale(v[128+thread]);
      for (uint h=0;h<8;++h) sum[h]=fma(x,(float2)(mine[(chunk*8+h)*64+key]),sum[h]);
    }
    for (uint h=0;h<8;++h) merged[h]=fma(sum[h],(float2)(sub_group_broadcast(factors,h)),merged[h]);
  }
  // Gate and Q16: a block of 32 channels, two subgroups, shares a scale; its codes are eight words of high bytes, and eight of low ones
  // 64 words on.
  for (uint h=0;h<8;++h) {
    const float2 gate=vload2(lane,qg+(unit*8+h)*512+256+thread*16);
    merged[h]=merged[h]*native_recip(sub_group_broadcast(mass,h))*native_recip(1.f+native_exp2(gate*-K));
    const float top=sub_group_reduce_max(fmax(fabs(merged[h].x),fabs(merged[h].y)));
    if (!lane) maxima[thread][h]=top;
  }
  barrier(CLK_LOCAL_MEM_FENCE);
  const uint token=first+row, blocks=kv_heads*64;
  for (uint h=0;h<8;++h) {
    const uint block=(kv*8+h)*8+thread/2;
    const float top=fmax(maxima[thread][h],maxima[thread^1][h]), inverse=top>0?32767.f*native_recip(top):0.f;
    if (!lane) words[block*m+token]=as_uint(top*(1.f/32767.f));
    global uchar* tile=(global uchar*)(words+m*blocks+((token/8)*blocks+block)*128+(token%8)*8+half_*4);
    const int2 c=convert_int2_rte(merged[h]*inverse);
    vstore2(convert_uchar2((c>>8)&255),lane,tile);
    vstore2(convert_uchar2(c&255),lane,tile+256);
  }
}

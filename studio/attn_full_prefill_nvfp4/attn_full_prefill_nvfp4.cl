// ze-options:
// Full attention of a prompt slice over NVFP4 keys and values, from query to gated Q16 tiles: the scores of all keys first, so that the
// highest peak is known before the first value is added and the runs of 64 keys never store their sums. Same order of additions, and so
// the same bits, as attn_g8_nvfp4 followed by attn_merge_q16_compact. A group holds eight tokens of one key head and unpacks 64 rows once;
// a subgroup takes four of the eight heads of one token, a lane 32 of the 256 channels. At most 2,048 visible keys.
#pragma OPENCL EXTENSION cl_intel_subgroups : enable
#pragma OPENCL EXTENSION cl_khr_fp16 : enable
#define K 1.44269504f
// E2M1 code (sign, two exponent bits, one mantissa bit) and E4M3 scale byte (127 is NaN); their product is exact in FP16.
float code(uint n) { return as_float(((n<<22)|(n<<28))&0x81C00000u)*0x1p126f; }
float scale(uint b) { return b==127?NAN:b>7?as_float((b<<20)+0x3C000000u):b*0x1p-9f; }
void unpack(global const uchar* rows, local half4* shared, uint chunk, uint kv, uint kv_heads, uint last, uint thread, uint lane) {
  for (uint r=4*thread;r<4*thread+4;++r) {
    global const uchar* row=rows+(min(chunk*64+r,last)*kv_heads+kv)*144;
    for (uint j=0;j<8;++j) {
      const uint at=16*lane+2*j, low=row[at], high=row[at+1];
      const float4 v=(float4)(code(low&15),code(low>>4),code(high&15),code(high>>4))*scale(row[128+2*lane+j/4]);
      vstore_half4(v,r*64+lane*8+j,(local half*)shared);
    }
  }
}
__attribute__((intel_reqd_sub_group_size(8),reqd_work_group_size(128,1,1)))
kernel void attn_full_prefill_nvfp4(global const float* q, global const float* qg, global const uint* keys, global const uint* values,
    global const uint* step, global float* weights, global uint* words, uint kv_heads, uint m, uint first) {
  local half4 shared[64*64];
  const uint lane=get_sub_group_local_id(), thread=get_sub_group_id(), kv=get_group_id(0), row=get_group_id(1)*8+thread/2;
  const uint unit=(row*kv_heads+kv)*2+(thread&1), visible=step[row*4]+1, chunks=(visible+63)/64, blocks=kv_heads*64;
  uint last=0;
  for (uint t=0;t<8;++t) last=max(last,step[(get_group_id(1)*8+t)*4]);
  global float* mine=weights+unit*8448;  // 32 chunks of 4 x 64 weights, then a peak and a total a chunk and head
  float peak[4]={-INFINITY,-INFINITY,-INFINITY,-INFINITY}, mass[4]={0,0,0,0};
  for (uint chunk=0;chunk<=last/64;++chunk) {
    unpack((global const uchar*)keys,shared,chunk,kv,kv_heads,last,thread,lane);
    barrier(CLK_LOCAL_MEM_FENCE);
    for (uint h=0;h<4 && chunk<chunks;++h) {
      global const float* query=q+(unit*4+h)*256+lane*32;
      float w[8], local_peak=-INFINITY, sum=0;
      for (uint i=0;i<8;++i) {  // eight keys a lane; every lane helps with every score
        for (uint l=0;l<8;++l) {
          const uint key=i*8+l;
          float s=0;
          for (uint j=0;j<8;++j) {
            const float4 a=vload4(j,query), b=vload_half4(key*64+lane*8+j,(local const half*)shared);
            const float dot4=fma(a.x,b.x,fma(a.y,b.y,fma(a.z,b.z,a.w*b.w)));
            s=j?s+dot4:dot4;
          }
          const float all=sub_group_reduce_add(s)*0.0625f;
          if (l==lane) w[i]=chunk*64+key<visible?all:-INFINITY;
        }
        local_peak=fmax(local_peak,w[i]);
      }
      const float top=sub_group_reduce_max(local_peak);
      for (uint i=0;i<8;++i) {
        w[i]=native_exp2((w[i]-top)*K);
        sum+=w[i];
        mine[(chunk*4+h)*64+i*8+lane]=w[i];
      }
      const float total=sub_group_reduce_add(sum);
      if (!lane) { mine[8192+chunk*8+h]=top; mine[8192+chunk*8+4+h]=total; }
      peak[h]=fmax(peak[h],top);
    }
    barrier(CLK_LOCAL_MEM_FENCE);
  }
  mem_fence(CLK_GLOBAL_MEM_FENCE);
  for (uint chunk=0;chunk<chunks;++chunk)
    for (uint h=0;h<4;++h) mass[h]=fma(mine[8192+chunk*8+4+h],native_exp2((mine[8192+chunk*8+h]-peak[h])*K),mass[h]);
  float4 merged[4][8];
  for (uint h=0;h<4;++h) for (uint j=0;j<8;++j) merged[h][j]=0;
  for (uint chunk=0;chunk<=last/64;++chunk) {
    unpack((global const uchar*)values,shared,chunk,kv,kv_heads,last,thread,lane);
    barrier(CLK_LOCAL_MEM_FENCE);
    for (uint h=0;h<4 && chunk<chunks;++h) {
      const float factor=native_exp2((mine[8192+chunk*8+h]-peak[h])*K);
      for (uint j=0;j<8;++j) {
        float4 part=0;
        for (uint key=0;key<64 && chunk*64+key<visible;++key)
          part=fma(vload_half4(key*64+lane*8+j,(local const half*)shared),(float4)(mine[(chunk*4+h)*64+key]),part);
        merged[h][j]=fma(part,(float4)(factor),merged[h][j]);
      }
    }
    barrier(CLK_LOCAL_MEM_FENCE);
  }
  // Gate and Q16: a block of 32 channels shares a scale; its codes are eight words of high bytes, and eight of low ones 64 words on.
  const uint token=first+row;
  for (uint h=0;h<4;++h) {
    const uint block=(kv*2+(thread&1))*32+h*8+lane;
    float top=0;
    for (uint j=0;j<8;++j) {
      const float4 gate=vload4(j,qg+(unit*4+h)*512+256+lane*32);
      merged[h][j]=merged[h][j]*native_recip(mass[h])*native_recip(1.f+native_exp2(gate*-K));
      const float4 a=fabs(merged[h][j]);
      top=fmax(top,fmax(fmax(a.x,a.y),fmax(a.z,a.w)));
    }
    const float inverse=top>0?32767.f*native_recip(top):0.f;
    words[block*m+token]=as_uint(top*(1.f/32767.f));
    global uint* tile=words+m*blocks+((token/8)*blocks+block)*128+(token%8)*8;
    for (uint j=0;j<8;++j) {
      const int4 c=convert_int4_rte(merged[h][j]*inverse);
      tile[j]=as_uint(convert_char4(c>>8));
      tile[64+j]=as_uint(convert_uchar4(c&255));
    }
  }
}

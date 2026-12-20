// ze-options:
#pragma OPENCL FP_CONTRACT OFF
#pragma OPENCL EXTENSION cl_khr_fp16 : enable
__attribute__((reqd_work_group_size(128,1,1),intel_reqd_sub_group_size(8)))
__kernel void vl_attention_small_slm(__global const float* qkv,__global float* output,uint rows) {
  const uint lid=get_local_id(0), sg=lid/8, lane=lid%8, head=get_group_id(1);
  __local float score[16*32], reduction[16*32];
  // The logical subgroup maps to hardware SIMD8; its lanes use consecutive
  // SLM words, one per lane. Each word stores a pair: channel/2 chooses the
  // pair and channel&1 selects the half. The round-trip preserves FP16 products.
  __local volatile half2 product_slot[128];
  for(uint pass=0;pass<2;++pass) {
    uint query=sg+pass*16;
    for(uint k=lane;k<32;k+=8) {
      float dot=0.0f;
      if(query<rows && k<rows) for(uint p=0;p<36;++p) {
        float2 q=vload2(0,qkv+query*3456+head*72+p*2)*(1.0f/sqrt(72.0f));
        half2 qh=convert_half2_rte(q);
        half2 kh=convert_half2_rte(vload2(0,qkv+k*3456+1152+head*72+p*2));
        product_slot[lid]=qh*kh;
        half2 product=product_slot[lid];
        dot+=convert_float(product.s0)+convert_float(product.s1);
      }
      score[sg*32+k]=(query<rows && k<rows)?dot:-INFINITY;
      reduction[sg*32+k]=(query<rows && k<rows)?dot+3.0f*0.6931f:-INFINITY;
    }
    barrier(CLK_LOCAL_MEM_FENCE);
    for(uint step=16;step;step/=2) {
      for(uint k=lane;k<step;k+=8) reduction[sg*32+k]=fmax(reduction[sg*32+k],reduction[sg*32+k+step]);
      barrier(CLK_LOCAL_MEM_FENCE);
    }
    const float maxv=reduction[sg*32];
    barrier(CLK_LOCAL_MEM_FENCE);
    for(uint k=lane;k<32;k+=8) {
      float ex=(query<rows && k<rows)?native_exp(score[sg*32+k]-maxv):0.0f;
      score[sg*32+k]=ex; reduction[sg*32+k]=ex;
    }
    barrier(CLK_LOCAL_MEM_FENCE);
    for(uint step=16;step;step/=2) {
      for(uint k=lane;k<step;k+=8) reduction[sg*32+k]+=reduction[sg*32+k+step];
      barrier(CLK_LOCAL_MEM_FENCE);
    }
    const float inv=1.0f/reduction[sg*32];
    if(query<rows) for(uint c=lane;c<72;c+=8) {
      half acc=(half)0.0f;
      for(uint k=0;k<rows;++k) {
        half v=convert_half_rte(qkv[k*3456+2304+head*72+c]);
        half p=convert_half_rte(score[sg*32+k]);
        acc=fma(v,p,acc);
      }
      output[query*1152+head*72+c]=convert_float(acc)*inv;
    }
    barrier(CLK_LOCAL_MEM_FENCE);
  }
}

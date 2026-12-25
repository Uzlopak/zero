// ze-options:
// Qwen4 35B prefill. The 64 Q8_0 rows are beta first, alpha second. Each group
// projects eight tokens onto 16 rows, splitting K=2048 across eight SIMD8 subgroups.
// Weights and scales as pack_q8_tiles gives them: rows in tiles of eight, 128-byte weight pieces and 16-byte scale pieces by turns.
// All buffers fit 32-bit offsets. Dispatch (4, tokens/8, 1) full groups only.
#pragma OPENCL EXTENSION cl_intel_subgroup_matrix_multiply_accumulate : enable
#pragma OPENCL EXTENSION cl_khr_fp16 : enable
#pragma OPENCL EXTENSION cl_intel_subgroups : enable
#pragma OPENCL EXTENSION cl_intel_subgroup_local_block_io : enable
__attribute__((intel_reqd_sub_group_size(8), reqd_work_group_size(64,1,1)))
kernel void gdn_rates(global const uint* restrict words, global const uint* restrict low,
                      global const uint* restrict weights, global const half* restrict scales,
                      global float* restrict beta, global float* restrict alpha) {
  const uint first=get_group_id(0)*16, token=get_group_id(1)*8;
  const uint part=get_sub_group_id(), lane=get_sub_group_local_id();
  float8 sum[2]={(float8)(0),(float8)(0)};
  // f16_pack_tiled stores channel / 2 as the pair word and channel & 1 as its half.
  // Each half-block has eight token rows, eight contiguous pair words per row.
  #pragma nounroll
  for (uint j=part;j<64;j+=8) {
    const uint at=token*1024+j*128;
    const int8 a=as_int8(intel_sub_group_block_read8(words+at));
    const int8 b=as_int8(intel_sub_group_block_read8(words+at+64));
    const int8 e=as_int8(intel_sub_group_block_read8(low+at));
    const int8 f=as_int8(intel_sub_group_block_read8(low+at+64));
    #pragma unroll
    for (uint c=0;c<2;++c) {
      const uint tile=(first+c*8)*64;
      const uint8 q=vload8(tile+j/4*32+lane*4+j%4,weights);
      const float scale=vload_half(tile+j/8*64+lane*8+j%8,scales);
      uint right[16];
      #pragma unroll
      for (uint w=0;w<8;++w) vstore2(as_uint2(convert_half4(as_char4(q[w]))),w,right);
      const int8 lo=as_int8(vload8(0,right)),hi=as_int8(vload8(1,right));
      float8 p=intel_sub_group_f16_f16_matrix_mad_k16(a,lo,(float8)(0));
      p=intel_sub_group_f16_f16_matrix_mad_k16(b,hi,p);
      p=intel_sub_group_f16_f16_matrix_mad_k16(e,lo,p);
      p=intel_sub_group_f16_f16_matrix_mad_k16(f,hi,p);
      sum[c]=fma(p,(float8)(scale),sum[c]);
    }
  }
  local float partial[2][8][64];  // [row group][token][part * 8 + lane]
  #pragma unroll
  for (uint c=0;c<2;++c)
    #pragma unroll
    for (uint t=0;t<8;++t) intel_sub_group_block_write((local uint*)&partial[c][t][part*8],as_uint(sum[c][t]));
  barrier(CLK_LOCAL_MEM_FENCE);
  // Subgroup p sums token p, whose eight parts lie side by side. Logical and native SIMD8 lane l reads word 8*i+l of
  // part i: unit stride keeps the lanes on consecutive banks.
  #pragma unroll
  for (uint c=0;c<2;++c) {
    float s=partial[c][part][lane];
    #pragma unroll
    for (uint i=1;i<8;++i) s+=partial[c][part][i*8+lane];
    const uint out=(token+part)*32+(first%32)+c*8+lane;
    if (first<32) beta[out]=s;
    else alpha[out]=s;
  }
}

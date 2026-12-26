// ze-options:
// First-layer IQ4_XS gate/up. The assembly keeps the pair table in GRFs.
// The two DPAS products reconstruct the signed INT16 dot before FP32 scaling.
// Each 32-row strip has four SIMD8 headers per K block, then four sets of
// 64-channel panels, one 256-byte panel per subgroup in each set.
// Bytes 0,2 pair adjacent low-plane indices, bytes 1,3 the corresponding high-plane indices.
#pragma OPENCL EXTENSION cl_intel_subgroup_matrix_multiply_accumulate : enable
#pragma OPENCL EXTENSION cl_khr_fp16 : enable
#pragma OPENCL EXTENSION cl_intel_subgroups : enable
#pragma OPENCL EXTENSION cl_intel_subgroups_short : enable
#define CT 2
#define TT 4
// The 16 codebook values.
int codebook(uint i) {
  const uint word = i < 4 ? 0xBFAD9881u : i < 8 ? 0xF6EADDCFu : i < 12 ? 0x26190D01u : 0x71594535u;
  return (as_int(word << (24u - 8u * (i & 3u))) >> 24);
}
__attribute__((intel_reqd_sub_group_size(8), reqd_work_group_size(64, 1, 1)))
kernel void moe_iq4xs_a16(global const uint* restrict words, global const uchar* restrict gate_weights, global const uint* restrict counts,
                          global const uchar* restrict up_weights, global const uint* restrict starts, global uint* restrict tiles_out, uint k, uint n,
                          uint capacity) {
  // A byte indexes two signed codebook values, channels j and j+16.
  local uint pairs[256];
  // Uniform across the work-group: a group past its expert's list leaves before the table and its barrier.
  if ((uint)get_group_id(0) * 8 * TT >= (counts[get_group_id(2)] & 0xFFFFu)) return;
  for (uint e = get_local_id(0); e < 256; e += 64) pairs[e] = ((uint)codebook(e&15)&255) | (((uint)codebook(e>>4)&255)<<8);
  barrier(CLK_LOCAL_MEM_FENCE);
  const uint expert = get_group_id(2), base = get_group_id(0) * 8 * TT, lane = get_sub_group_local_id();
  const uint first = get_group_id(1) * 64 + get_sub_group_id() * 8;
  // A length is in the lower half. The upper half is a pool slot's distance from the expert's number (expert_lists).
  const uint count = counts[expert] & 0xFFFFu, slot = expert + (uint)((int)counts[expert] >> 16);
  // Token tiles holding a token of the list; uniform across the subgroup.
  const uint tiles = min((count - base + 7) / 8, (uint)TT);
  (void)capacity;
  // Each eight-entry tile stores both operand planes, then the scales.
  const uint tile_at = (starts[expert] + base) / 8 * (k / 32) * 136;
  float8 sums[TT][CT];
  #pragma unroll
  for (uint t = 0; t < TT; ++t)
    #pragma unroll
    for (uint c = 0; c < CT; ++c) sums[t][c] = (float8)(0.0f);
  // Both projections use the same eight-row panel in their original weight tensors.
  const uint group = (slot * n + first) / 8;
  const uint rows = (group / 4) * (k / 256) * 4352 + (group % 4) * 64;
  #pragma nounroll
  for (uint g = 0; g < k / 32; ++g) {
    const uint j = g % 8;
    int8 right[CT];
    float weight[CT];
    #pragma unroll
    for (uint c = 0; c < CT; ++c) {
      global const uchar* block = (c ? up_weights : gate_weights) + rows + (g / 8) * 4352;
      const float d = convert_float(as_half(intel_sub_group_block_read_us((global const ushort*)block)));
      const uint high = intel_sub_group_block_read_us((global const ushort*)(block + 16));
      const uint low = intel_sub_group_block_read((global const uint*)(block + 32));
      const uint bits = ((low >> (4 * j)) & 15u) | (((high >> (2 * j)) & 3u) << 4);
      weight[c] = d * (float)((int)bits - 32);
      // Lane l: words 4j..4j+3 of its row.
      const uint h = (group % 4);
      const uint4 raw = intel_sub_group_block_read4((global const uint*)(block + 256 + h * 192 + (j / 2) * 1024 + (j % 2) * 128));
      uint b[8];
      #pragma unroll
      for (uint w = 0; w < 4; ++w) {
        const uint delta = (raw[w] ^ (raw[w] >> 4)) & 0x00F000F0u;
        const uchar4 idx=as_uchar4(raw[w] ^ delta ^ (delta << 4));
        b[2*w]=pairs[idx.x] | (pairs[idx.y]<<16);
        b[2*w+1]=pairs[idx.z] | (pairs[idx.w]<<16);
      }
      right[c]=as_int8(vload8(0,b));
    }
    #pragma unroll
    for (uint t = 0; t < TT; ++t) {
      if (t >= tiles) break;
      global const uint* start=words+tile_at+t*(k/32)*136;
      global const uint* p=start+g*128;
      const int8 high=as_int8(intel_sub_group_block_read8(p));
      const uint8 low=intel_sub_group_block_read8(p+64);
      const float8 scale=as_float8(vload8(0,start+4*k+g*8));
      #pragma unroll
      for (uint c = 0; c < CT; ++c) {
        const int8 upper=intel_sub_group_i8_i8_matrix_mad_k32(high,right[c],(int8)0);
        const int8 prod=intel_sub_group_u8_i8_matrix_mad_k32(low,right[c],upper*256);
        sums[t][c]=fma(convert_float8(prod),scale*weight[c],sums[t][c]);
      }
    }
  }
  #pragma unroll
  for (uint t = 0; t < TT; ++t) {
    if (t >= tiles) break;
    const uint channel=first+lane;
    const uint tile=(starts[expert]+base+t*8)*(n/2);
    // The input pack repeats the last live token in a partial eight-entry tile.
    // Its matrix outputs therefore reproduce the retained output pack's repeated tail.
    #pragma unroll
    for (uint i=0;i<8;++i) {
      const float gate=sums[t][0][i], up=sums[t][1][i];
      const float value=gate*native_recip(1.0f+native_exp(-gate))*up;
      const uint bits=(uint)as_ushort(convert_half_rte(value));
      // Native SIMD8 lanes own eight adjacent output channels. Pair neighboring
      // lanes into one word; channel/2 is the word and channel&1 selects its half.
      // Down operands keep eight consecutive words per entry, 64 words per half,
      // and 128 words per 32-channel step, matching moe_tile_f16's block writes.
      const uint other=intel_sub_group_shuffle_xor(bits,1u);
      const uint word=tile+(channel/32)*128+((channel/16)&1)*64+i*8+(channel&15)/2;
      if (!(lane&1)) tiles_out[word]=bits|(other<<16);
    }
  }
}

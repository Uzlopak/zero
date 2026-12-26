// ze-options:
// Stateful addressing: all buffers are under 4 GB, checked on the host; offsets are 32-bit.
// Joint IQ4_XS gate/up products consume the retained expert-list FP16 activations
// and write SiLU(gate)*up directly into the down projection's tiled FP16 operands.
// The weights stay exact: the engine multiplies the int8 codebook entries, which FP16 holds exactly,
// and the scale per 32 is applied in FP32 before the original SiLU and FP16 RTE.
// Each 32-row strip has four SIMD8 headers per K block, then four sets of
// 64-channel panels, one 256-byte panel per subgroup in each set.
// Bytes 0,2 pair adjacent low-plane indices, bytes 1,3 the corresponding high-plane indices.
// The assembly multiplies with dpasw: threads 2n and 2n + 1 load four of a tile's eight token rows each and both
// use all eight, with the same bits. They need EU fusion on and the same jumps.
// The OpenCL reference covers four eight-token tiles per subgroup. The native
// SIMD8 assembly shares both weight panels across up to eight tiles (64 entries)
// and uses ceil(capacity / 64) along x. The other grid dimensions are unchanged.
// It decodes gate and up B operands once per 32 K values and shares each A operand
// between them, retaining both FP32 sums until the original SiLU and rounding.
// CT indexes gate and up of the same eight output rows. The two projections retain
// their original accumulation order; their 64 FP32 accumulator values per lane
// replace the original two row tiles. Reference grid: (ceil(capacity / 32), n / 32, experts).
#pragma OPENCL EXTENSION cl_intel_subgroup_matrix_multiply_accumulate : enable
#pragma OPENCL EXTENSION cl_khr_fp16 : enable
#pragma OPENCL EXTENSION cl_intel_subgroups : enable
#pragma OPENCL EXTENSION cl_intel_subgroups_short : enable
#define CT 2
#define TT 4
// The 16 codebook values.
float codebook(uint i) {
  const uint word = i < 4 ? 0xBFAD9881u : i < 8 ? 0xF6EADDCFu : i < 12 ? 0x26190D01u : 0x71594535u;
  return (float)(as_int(word << (24u - 8u * (i & 3u))) >> 24);
}
__attribute__((intel_reqd_sub_group_size(8), reqd_work_group_size(32, 1, 1)))
kernel void moe_iq4xs_joint(global const uint* restrict words, global const uchar* restrict gate_weights, global const uint* restrict counts,
                          global const uchar* restrict up_weights, global const uint* restrict starts, global uint* restrict tiles_out, uint k, uint n,
                          uint capacity) {
  // pairs[i] = the FP16 codebook values of nibbles i & 15 and i >> 4, low half first: two neighbouring
  // nibbles of a row index one entry, which is a ready word of the matrix engine's B operand.
  local uint pairs[256];
  // Uniform across the work-group: a group past its expert's list leaves before the table and its barrier.
  if ((uint)get_group_id(0) * 8 * TT >= (counts[get_group_id(2)] & 0xFFFFu)) return;
  for (uint e = get_local_id(0); e < 256; e += 32) pairs[e] = as_uint((half2)(convert_half(codebook(e & 15u)), convert_half(codebook(e >> 4))));
  barrier(CLK_LOCAL_MEM_FENCE);
  const uint expert = get_group_id(2), base = get_group_id(0) * 8 * TT, lane = get_sub_group_local_id();
  const uint first = get_group_id(1) * 32 + get_sub_group_id() * 8;
  // A length is in the lower half. The upper half is a pool slot's distance from the expert's number (expert_lists).
  const uint count = counts[expert] & 0xFFFFu, slot = expert + (uint)((int)counts[expert] >> 16);
  // Token tiles holding a token of the list; uniform across the subgroup.
  const uint tiles = min((count - base + 7) / 8, (uint)TT);
  (void)capacity;
  // The group's tiles: tile t step g holds the A operands lo then hi, 128 dwords.
  const uint tile_at = (starts[expert] + base) * (k / 2);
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
    int8 right_lo[CT], right_hi[CT];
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
      uint b_lo[8], b_hi[8];
      #pragma unroll
      for (uint w = 0; w < 4; ++w) {
        const uchar4 idx = as_uchar4(raw[w]);
        b_lo[2 * w] = pairs[idx.x];
        b_lo[2 * w + 1] = pairs[idx.z];
        b_hi[2 * w] = pairs[idx.y];
        b_hi[2 * w + 1] = pairs[idx.w];
      }
      right_lo[c] = as_int8(vload8(0, b_lo));
      right_hi[c] = as_int8(vload8(0, b_hi));
    }
    #pragma unroll
    for (uint t = 0; t < TT; ++t) {
      if (t >= tiles) break;
      global const uint* p = words + tile_at + t * 4 * k + g * 128;
      const int8 a_lo = as_int8(intel_sub_group_block_read8(p));
      const int8 a_hi = as_int8(intel_sub_group_block_read8(p + 64));
      #pragma unroll
      for (uint c = 0; c < CT; ++c) {
        float8 prod = intel_sub_group_f16_f16_matrix_mad_k16(a_lo, right_lo[c], (float8)(0.0f));
        prod = intel_sub_group_f16_f16_matrix_mad_k16(a_hi, right_hi[c], prod);
        sums[t][c] = fma(prod, (float8)(weight[c]), sums[t][c]);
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

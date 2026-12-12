// ze-options:
// Stateful addressing: q4, partials, keys, values and cells are each under 4 GB (qwen4_ze_prefill.cpp and
// qwen4_ze_record.cpp check them), so every index below is a 32-bit offset from the buffer, never a stepped pointer.
// attn_g8 over the positions QSA keeps (src/qwen4/reference/qwen4_qsa.hpp): 8 query heads share one KV head, width 256. Group
// x = KV head, y = a contiguous run of 64-key chunks of the token's cell list, which attn_merge joins, z = a token
// of a run (its q, partials and cell row follow the previous token's; one-token decode runs z = 1); 128
// work-items = 16 subgroups of 8. keys, values: [position][kv head][256]. Partials per (query head, run): 256
// sums, peak score, total. cells[token] (qsa_select, `width` dwords a row) = {count, the positions, ascending}.
// Chunk by chunk the arithmetic is attn_g8's: with the list 0..position (a token that does not select) the
// partials equal attn_g8's bit for bit.
// Values are block-read: lane l gets words l and 8 + l of the subgroup's 16 (a block read of N words gives lane l
// the words l, 8 + l, ..), so work-item T owns channels 16 g + l and 16 g + 8 + l, g its subgroup, and the partials
// are block-written the same way: each channel's arithmetic and place in the partials are unchanged. Keys and the
// query stay float4 loads: a block read would give a lane words l, 8 + l, 16 + l, 24 + l and change the order of
// each dot product's sum.
#pragma OPENCL EXTENSION cl_intel_subgroups : enable
#define HEADS 8
#define CHUNK 64
__attribute__((intel_reqd_sub_group_size(8), reqd_work_group_size(128, 1, 1)))
kernel void attn_qsa(global const float4* q4, global float* partials, global const float4* keys,
                       global const float2* values, global const uint* cells, uint width, uint kv_heads) {
  // The run count as a uint: size_t would make the division below 64-bit, which the hardware emulates.
  const uint token = get_group_id(2), runs = get_num_groups(1);
  const uint q_at = token * kv_heads * HEADS * 64, out_at = token * kv_heads * HEADS * runs * 258, row = token * width;
  const uint kv = get_group_id(0), segment = get_group_id(1);
  const uint tid = get_local_id(0), lane = get_sub_group_local_id(), subgroup = get_sub_group_id();
  const uint count = cells[row], chunks = (count + CHUNK - 1) / CHUNK;
  const uint per = (chunks + runs - 1) / runs;
  const uint begin = segment * per, end = min(chunks, begin + per);
  // A run past the visible keys writes only its peak (-inf) and total (0): attn_merge reads no sums of it.
  if (begin >= end) {
    if (tid < HEADS) {
      const uint base = ((kv * HEADS + tid) * runs + segment) * 258;
      partials[out_at + base + 256] = -INFINITY;
      partials[out_at + base + 257] = 0.0f;
    }
    return;
  }
  local float4 query[HEADS * 64];
  local float coeff[CHUNK * HEADS];
  local float peak[HEADS], total[HEADS], keep[HEADS];
  local uint cell[CHUNK];
  for (uint i = tid; i < HEADS * 64; i += 128) query[i] = q4[q_at + kv * HEADS * 64 + i];
  if (tid < HEADS) { peak[tid] = -INFINITY; total[tid] = 0.0f; keep[tid] = 1.0f; }
  float2 acc[HEADS];
  #pragma unroll
  for (uint h = 0; h < HEADS; ++h) acc[h] = (float2)(0.0f);
  barrier(CLK_LOCAL_MEM_FENCE);
  #pragma nounroll
  for (uint chunk = begin; chunk < end; ++chunk) {
    const uint from = chunk * CHUNK, here = min((uint)CHUNK, count - from);
    // The chunk's positions, read once into SLM for the scores and the values below.
    if (tid < here) cell[tid] = cells[row + 1 + from + tid];
    barrier(CLK_LOCAL_MEM_FENCE);
    // A subgroup scores one key against all heads: lane L holds the float4 columns part*8+L.
    #pragma nounroll
    for (uint i = subgroup; i < here; i += 16) {
      const uint base = (cell[i] * kv_heads + kv) * 64 + lane;
      float score[HEADS] = {0.0f, 0.0f, 0.0f, 0.0f, 0.0f, 0.0f, 0.0f, 0.0f};
      #pragma nounroll
      for (uint part = 0; part < 8; ++part) {
        const float4 key = keys[base + part * 8];
        #pragma unroll
        for (uint h = 0; h < HEADS; ++h) score[h] += dot(key, query[h * 64 + part * 8 + lane]);
      }
      #pragma unroll
      for (uint h = 0; h < HEADS; ++h) {
        const float sum = sub_group_reduce_add(score[h]) * 0.0625f;  // 1 / sqrt(256)
        if (lane == 0) coeff[i * HEADS + h] = sum;
      }
    }
    barrier(CLK_LOCAL_MEM_FENCE);
    // One subgroup per head: rescale to the running peak (online softmax).
    if (subgroup < HEADS) {
      float local_peak = -INFINITY;
      for (uint i = lane; i < here; i += 8) local_peak = fmax(local_peak, coeff[i * HEADS + subgroup]);
      const float next = fmax(peak[subgroup], sub_group_reduce_max(local_peak));
      float sum = 0.0f;
      for (uint i = lane; i < here; i += 8) {
        const float weight = native_exp(coeff[i * HEADS + subgroup] - next);
        coeff[i * HEADS + subgroup] = weight;
        sum += weight;
      }
      sum = sub_group_reduce_add(sum);
      if (lane == 0) {
        const float decay = native_exp(peak[subgroup] - next);
        keep[subgroup] = decay;
        total[subgroup] = total[subgroup] * decay + sum;
        peak[subgroup] = next;
      }
    }
    barrier(CLK_LOCAL_MEM_FENCE);
    // Lane l of subgroup g owns channels 16 g + l and 16 g + 8 + l of every head.
    #pragma unroll
    for (uint h = 0; h < HEADS; ++h) acc[h] *= keep[h];
    // Four keys' reads go out before their products, which still add key by key to each accumulator: the same
    // order as one key at a time.
    const uint v_at = kv * 128 + subgroup * 8, stride = kv_heads * 128;
    uint i = 0;
    #pragma nounroll
    for (; i + 4 <= here; i += 4) {
      const float2 v0 = as_float2(intel_sub_group_block_read2((global const uint*)(values + (cell[i] * stride + v_at))));
      const float2 v1 = as_float2(intel_sub_group_block_read2((global const uint*)(values + (cell[i + 1] * stride + v_at))));
      const float2 v2 = as_float2(intel_sub_group_block_read2((global const uint*)(values + (cell[i + 2] * stride + v_at))));
      const float2 v3 = as_float2(intel_sub_group_block_read2((global const uint*)(values + (cell[i + 3] * stride + v_at))));
      #pragma unroll
      for (uint h = 0; h < HEADS; ++h) {
        acc[h] += coeff[i * HEADS + h] * v0;
        acc[h] += coeff[(i + 1) * HEADS + h] * v1;
        acc[h] += coeff[(i + 2) * HEADS + h] * v2;
        acc[h] += coeff[(i + 3) * HEADS + h] * v3;
      }
    }
    #pragma nounroll
    for (; i < here; ++i) {
      const float2 value = as_float2(intel_sub_group_block_read2((global const uint*)(values + (cell[i] * stride + v_at))));
      #pragma unroll
      for (uint h = 0; h < HEADS; ++h) acc[h] += coeff[i * HEADS + h] * value;
    }
    barrier(CLK_LOCAL_MEM_FENCE);
  }
  #pragma unroll
  for (uint h = 0; h < HEADS; ++h) {
    const uint base = ((kv * HEADS + h) * runs + segment) * 258;
    intel_sub_group_block_write2((global uint*)(partials + (out_at + base + subgroup * 16)), as_uint2(acc[h]));
    if (tid == h) { partials[out_at + base + 256] = peak[h]; partials[out_at + base + 257] = total[h]; }
  }
}

// ze-options:
// Stateful addressing: q4, partials, keys and values are each under 4 GB (qwen4_ze_prefill.cpp and qwen4_ze_record.cpp
// check them), so every index below is a 32-bit offset from the buffer, never a stepped pointer.
// Qwen4 single-token attention: 8 query heads share one KV head, width 256. Group x = KV head, y = a
// contiguous run of 64-key chunks, which attn_merge joins, z = a token of a prompt chunk (its q, partials and
// step entry follow the previous token's; one-token decode runs z = 1); 128 work-items = 16 subgroups of 8.
// keys, values: [position][kv head][256]. Partials per (query head, run): 256 sums, peak score, total.
// step = {position, ...}: keys 0..position are visible.
// Values are block-read: lane l gets words l and 8 + l of the subgroup's 16 (a block read of N words gives lane l
// the words l, 8 + l, ..), so work-item T owns channels 16 g + l and 16 g + 8 + l, g its subgroup, and the partials
// are block-written the same way: each channel's arithmetic and place in the partials are unchanged. Keys and the
// query stay float4 loads: a block read would give a lane words l, 8 + l, 16 + l, 24 + l and change the order of
// each dot product's sum.
#pragma OPENCL EXTENSION cl_intel_subgroups : enable
#define HEADS 8
#define CHUNK 64
__attribute__((intel_reqd_sub_group_size(8), reqd_work_group_size(128, 1, 1)))
kernel void attn_g8(global const float4* q4, global float* partials, global const float4* keys,
                    global const float2* values, global const uint* step, uint kv_heads) {
  // runs as a uint: get_num_groups() is a size_t, and a 64-bit division costs ~130 emulated instructions.
  const uint token = get_group_id(2), runs = get_num_groups(1);
  const uint q_at = token * kv_heads * HEADS * 64, out_at = token * kv_heads * HEADS * runs * 258;
  const uint kv = get_group_id(0), segment = get_group_id(1);
  const uint tid = get_local_id(0), lane = get_sub_group_local_id(), subgroup = get_sub_group_id();
  const uint count = step[token * 4] + 1, chunks = (count + CHUNK - 1) / CHUNK;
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
  for (uint i = tid; i < HEADS * 64; i += 128) query[i] = q4[q_at + kv * HEADS * 64 + i];
  if (tid < HEADS) { peak[tid] = -INFINITY; total[tid] = 0.0f; keep[tid] = 1.0f; }
  float2 acc[HEADS];
  #pragma unroll
  for (uint h = 0; h < HEADS; ++h) acc[h] = (float2)(0.0f);
  barrier(CLK_LOCAL_MEM_FENCE);
  #pragma nounroll
  for (uint chunk = begin; chunk < end; ++chunk) {
    const uint from = chunk * CHUNK, here = min((uint)CHUNK, count - from);
    // A subgroup scores one key against all heads: lane L holds the float4 columns part*8+L.
    // Key i's float4 columns are base + part * 8; base steps by 16 keys.
    uint base = ((from + subgroup) * kv_heads + kv) * 64 + lane;
    #pragma nounroll
    for (uint i = subgroup; i < here; i += 16, base += 16 * kv_heads * 64) {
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
    // Key i's values are at + kv_heads * 128 i (float2s). Four keys' reads go out before their products, which
    // still add key by key to each accumulator: the same order as one key at a time.
    uint i = 0, at = (from * kv_heads + kv) * 128 + subgroup * 8;
    const uint stride = kv_heads * 128;
    #pragma nounroll
    for (; i + 4 <= here; i += 4, at += 4 * stride) {
      const float2 v0 = as_float2(intel_sub_group_block_read2((global const uint*)(values + at)));
      const float2 v1 = as_float2(intel_sub_group_block_read2((global const uint*)(values + (at + stride))));
      const float2 v2 = as_float2(intel_sub_group_block_read2((global const uint*)(values + (at + 2 * stride))));
      const float2 v3 = as_float2(intel_sub_group_block_read2((global const uint*)(values + (at + 3 * stride))));
      #pragma unroll
      for (uint h = 0; h < HEADS; ++h) {
        acc[h] += coeff[i * HEADS + h] * v0;
        acc[h] += coeff[(i + 1) * HEADS + h] * v1;
        acc[h] += coeff[(i + 2) * HEADS + h] * v2;
        acc[h] += coeff[(i + 3) * HEADS + h] * v3;
      }
    }
    #pragma nounroll
    for (; i < here; ++i, at += stride) {
      const float2 value = as_float2(intel_sub_group_block_read2((global const uint*)(values + at)));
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

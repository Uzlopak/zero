// attn_g8 over the positions QSA keeps (src/qwen4_qsa.hpp): 8 query heads share one KV head, width 256. Group
// x = KV head, y = a contiguous run of 64-key chunks of the token's cell list, which attn_merge joins, z = a token
// of a run (its q, partials and cell row follow the previous token's; one-token decode runs z = 1); 128
// work-items = 16 subgroups of 8. keys, values: [position][kv head][256]. Partials per (query head, run): 256
// sums, peak score, total. cells[token] (qsa_select, `width` dwords a row) = {count, the positions, ascending}.
// Chunk by chunk the arithmetic is attn_g8's: with the list 0..position (a token that does not select) the
// partials equal attn_g8's bit for bit.
#define HEADS 8
#define CHUNK 64
__attribute__((intel_reqd_sub_group_size(8), reqd_work_group_size(128, 1, 1)))
kernel void attn_qsa(global const float4* q4, global float* partials, global const float4* keys,
                       global const float2* values, global const uint* cells, uint width, uint kv_heads) {
  // The run count as a uint: size_t would make the division below 64-bit, which the hardware emulates.
  const uint token = get_group_id(2), runs = get_num_groups(1);
  q4 += (size_t)token * kv_heads * HEADS * 64;
  partials += (size_t)token * kv_heads * HEADS * runs * 258;
  cells += token * width;
  const uint kv = get_group_id(0), segment = get_group_id(1);
  const uint tid = get_local_id(0), lane = get_sub_group_local_id(), subgroup = get_sub_group_id();
  const uint count = cells[0], chunks = (count + CHUNK - 1) / CHUNK;
  const uint per = (chunks + runs - 1) / runs;
  const uint begin = segment * per, end = min(chunks, begin + per);
  // A run past the visible keys writes only its peak (-inf) and total (0): attn_merge reads no sums of it.
  if (begin >= end) {
    if (tid < HEADS) {
      const uint base = ((kv * HEADS + tid) * runs + segment) * 258;
      partials[base + 256] = -INFINITY;
      partials[base + 257] = 0.0f;
    }
    return;
  }
  local float4 query[HEADS * 64];
  local float coeff[CHUNK * HEADS];
  local float peak[HEADS], total[HEADS], keep[HEADS];
  local uint cell[CHUNK];
  for (uint i = tid; i < HEADS * 64; i += 128) query[i] = q4[kv * HEADS * 64 + i];
  if (tid < HEADS) { peak[tid] = -INFINITY; total[tid] = 0.0f; keep[tid] = 1.0f; }
  float2 acc[HEADS];
  #pragma unroll
  for (uint h = 0; h < HEADS; ++h) acc[h] = (float2)(0.0f);
  barrier(CLK_LOCAL_MEM_FENCE);
  #pragma nounroll
  for (uint chunk = begin; chunk < end; ++chunk) {
    const uint from = chunk * CHUNK, here = min((uint)CHUNK, count - from);
    // The chunk's positions, read once into SLM for the scores and the values below.
    if (tid < here) cell[tid] = cells[1 + from + tid];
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
    // Work-item T owns channels 2T and 2T+1 of every head.
    #pragma unroll
    for (uint h = 0; h < HEADS; ++h) acc[h] *= keep[h];
    // here >= 1: chunk < end <= chunks puts from below count, so a do-while needs no empty-loop path.
    uint i = 0;
    #pragma nounroll
    do {
      const float2 value = values[(cell[i] * kv_heads + kv) * 128 + tid];
      #pragma unroll
      for (uint h = 0; h < HEADS; ++h) acc[h] += coeff[i * HEADS + h] * value;
    } while (++i < here);
    barrier(CLK_LOCAL_MEM_FENCE);
  }
  #pragma unroll
  for (uint h = 0; h < HEADS; ++h) {
    const uint base = ((kv * HEADS + h) * runs + segment) * 258;
    vstore2(acc[h], tid, partials + base);
    if (tid == h) { partials[base + 256] = peak[h]; partials[base + 257] = total[h]; }
  }
}

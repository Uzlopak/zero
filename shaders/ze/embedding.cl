// Token embedding (port of the raw-row path of shaders/embedding_norm.comp): y[token][channel] = scale * int8 for row ids[token]
// of a Q8_0 table. Unlike the Vulkan kernel, the ids are a plain array of uints (the greedy result buffer can be passed directly
// for the next decode step). Table: n rows of k int8, row-major, as words; scales: one half per 32-weight block, two per dword,
// blocks numbered row * (k / 32) + channel / 32 across rows. One group of 128 per token; tokens >= m or ids >= n are skipped.
__attribute__((intel_reqd_sub_group_size(16), reqd_work_group_size(128, 1, 1)))
kernel void embedding(global const uint* ids, global const uint* payload, global const uint* scales, global float* y,
                      uint m, uint k, uint n) {
  const uint token = get_group_id(0), lane = get_local_id(0);
  if (token >= m) return;
  const uint row = ids[token];
  if (row >= n) return;
  // Stepping by 128 channels: 4 blocks (scale halves), 32 words, 128 outputs. The byte within a word,
  // channel & 3, is lane & 3 on every trip.
  global const half* scale_at = (global const half*)scales + row * (k / 32) + lane / 32;
  global const uint* word_at = payload + row * (k / 4) + lane / 4;
  global float* out = y + token * k + lane;
  const uint shift = 24 - 8 * (lane & 3);
  #pragma nounroll
  for (uint channel = lane; channel < k; channel += 128, scale_at += 4, word_at += 32, out += 128)
    *out = vload_half(0, scale_at) * (float)((int)(*word_at << shift) >> 24);
}

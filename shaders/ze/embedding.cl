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
  #pragma nounroll
  for (uint channel = lane; channel < k; channel += 128) {
    const uint block = row * (k / 32) + channel / 32;
    const float scale = vload_half2(0, (global const half*)(scales + block / 2))[block & 1];
    const uint word = payload[row * (k / 4) + channel / 4];
    y[token * k + channel] = scale * (float)((int)(word << (24 - 8 * (channel & 3))) >> 24);
  }
}

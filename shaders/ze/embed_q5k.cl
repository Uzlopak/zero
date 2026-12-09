// Qwen4 token embedding: row ids[0] of a Q5_K table, copied into every residual stream.
// y[s][i] = d * scale[j] * q - dmin * min[j]; j = sub-block of 32, q five bits. Blocks of 256 values are
// 176 bytes: d, dmin, 12 bytes of 6-bit scales and mins, 32 bytes of fifth bits, 128 nibble bytes.
// One work-item per channel; ids outside the table do nothing.
__attribute__((intel_reqd_sub_group_size(16), reqd_work_group_size(128, 1, 1)))
kernel void embed_q5k(global const uint* ids, global const uchar* table, global float* y, uint hidden,
                      uint streams, uint vocab) {
  const uint i = get_global_id(0), row = ids[0];
  if (i >= hidden || row >= vocab || streams == 0) return;
  global const uchar* block = table + ((size_t)row * (hidden / 256) + i / 256) * 176;
  const uint j = (i % 256) / 32, l = i % 32;
  global const uchar* s = block + 4;
  uint scale, minimum;
  if (j < 4) {
    scale = s[j] & 63u;
    minimum = s[j + 4] & 63u;
  } else {
    scale = (s[j + 4] & 15u) | ((s[j - 4] >> 6) << 4);
    minimum = (s[j + 4] >> 4) | ((s[j] >> 6) << 4);
  }
  const uint byte = block[48 + (j / 2) * 32 + l];
  const uint q = ((j & 1) ? byte >> 4 : byte & 15u) | (((block[16 + l] >> j) & 1u) << 4);
  const float d = vload_half(0, (global const half*)block), dmin = vload_half(1, (global const half*)block);
  const float value = d * (float)scale * (float)q - dmin * (float)minimum;
  // Every stream starts as the embedding: the output steps by one stream of hidden values.
  global float* out = y + i;
  #pragma nounroll
  for (uint stream = 0; stream < streams; ++stream, out += hidden) *out = value;
}

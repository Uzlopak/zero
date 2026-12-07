// The engram rows the CPU read, as stored (Q8_0: an FP16 scale and 32 int8 per 34 bytes), to FP32.
__attribute__((intel_reqd_sub_group_size(16), reqd_work_group_size(128, 1, 1)))
kernel void ple_decode(global const uchar* rows, global float* y, uint n) {
  const uint i = get_global_id(0);
  if (i >= n) return;
  global const uchar* block = rows + (size_t)(i / 32) * 34;
  y[i] = vload_half(0, (global const half*)block) * (float)((global const char*)block)[2 + i % 32];
}

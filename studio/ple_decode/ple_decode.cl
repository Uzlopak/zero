// Q8_0 engram rows [token][n/32 blocks of 34 bytes] to FP32 [token][channel].
// Grid: (ceil(n/128), tokens, 1); n is a multiple of 32.
__attribute__((intel_reqd_sub_group_size(8), reqd_work_group_size(128, 1, 1)))
kernel void ple_decode(global const uchar* rows, global float* y, uint n) {
  const uint i=get_global_id(0), token=get_group_id(1);
  if (i>=n) return;
  const size_t at=(size_t)token*n+i;
  global const uchar* block=rows+(at/32)*34;
  y[at]=vload_half(0,(global const half*)block)*(float)((global const char*)block)[2+i%32];
}

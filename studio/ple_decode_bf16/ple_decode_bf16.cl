// The selected BF16 table rows are contiguous across heads and tokens.
// Widen by copying the 16 stored bits into the high half of each FP32 word.
__attribute__((intel_reqd_sub_group_size(8), reqd_work_group_size(128, 1, 1)))
kernel void ple_decode_bf16(global const ushort* rows, global uint* y, uint n) {
  const uint i=get_global_id(0);
  if (i>=n) return;
  const size_t at=(size_t)get_group_id(1)*n+i;
  y[at]=(uint)rows[at]<<16;
}

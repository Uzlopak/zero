// The hyper-connection down epilogue for a down projection made by a plain dense kernel (the MTP block's
// Q5_K matrices): low[i] *= scale, then values below rank through SiLU, in place, as hc_down_decode stores them.
// Grid: one item per value, (rows + 127) / 128 groups.
__attribute__((intel_reqd_sub_group_size(8), reqd_work_group_size(128, 1, 1)))
kernel void hc_low(global float* low, uint rows, uint rank, float scale) {
  const uint i = get_global_id(0);
  if (i >= rows) return;
  const float v = low[i] * scale;
  low[i] = i < rank ? v / (1.0f + exp(-v)) : v;
}

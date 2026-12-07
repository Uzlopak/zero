// The low-rank row of a Qwen4 hyper-connection: every value is scaled by 1/streams,
// the first `rank` then go through SiLU; the inject logits after them stay linear.
__attribute__((intel_reqd_sub_group_size(16), reqd_work_group_size(64, 1, 1)))
kernel void hc_silu(global float* low, uint rank, uint rows, float scale) {
  const uint i = get_global_id(0);
  if (i >= rows) return;
  const float v = low[i] * scale;
  low[i] = i < rank ? v / (1.0f + exp(-v)) : v;
}

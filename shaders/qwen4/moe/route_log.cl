// log[offset + i] = routes[i] for i < words: one layer's routes kept apart from the next layer's, so a measurement run can read
// which experts a step used (ZERO_ZE_ROUTES=1, see Qwen4ZeVerify). Grid ((words + 127) / 128).
__attribute__((intel_reqd_sub_group_size(8), reqd_work_group_size(128, 1, 1)))
kernel void route_log(global const uint* routes, global uint* log, uint words, uint offset) {
  const uint i = get_global_id(0);
  if (i < words) log[offset + i] = routes[i];
}

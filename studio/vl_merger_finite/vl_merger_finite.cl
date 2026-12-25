// ze-options:
__attribute__((intel_reqd_sub_group_size(8), reqd_work_group_size(256,1,1)))
kernel void vl_merger_finite(global const float* rows, global uint* flag, uint count) {
  const uint lane=get_local_id(0);
  local uint bad[256];
  uint invalid=0;
  for (uint i=lane;i<count;i+=256) invalid |= (as_uint(rows[i]) & 0x7f800000u)==0x7f800000u;
  bad[lane]=invalid;
  barrier(CLK_LOCAL_MEM_FENCE);
  for (uint stride=128;stride;stride/=2) {
    if (lane<stride) bad[lane] |= bad[lane+stride];
    barrier(CLK_LOCAL_MEM_FENCE);
  }
  if (!lane) *flag=bad[0]==0;
}

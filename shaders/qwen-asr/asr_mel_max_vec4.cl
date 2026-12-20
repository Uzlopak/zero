__attribute__((intel_reqd_sub_group_size(8)))
kernel void asr_mel_max_vec4(global const float* mel, global float* maximum, uint count) {
  local float partial[256];
  const uint lane = get_local_id(0), width = get_local_size(0);
  float value = -INFINITY;
  for (size_t i = lane; i < count / 4; i += width) {
    const float4 v = vload4(i, mel);
    value = fmax(value, v.x); value = fmax(value, v.y);
    value = fmax(value, v.z); value = fmax(value, v.w);
  }
  const size_t tail = (size_t)(count / 4) * 4 + lane;
  if (tail < count) value = fmax(value, mel[tail]);
  partial[lane] = value;
  barrier(CLK_LOCAL_MEM_FENCE);
  for (uint stride = width / 2; stride; stride /= 2) {
    if (lane < stride) partial[lane] = fmax(partial[lane], partial[lane + stride]);
    barrier(CLK_LOCAL_MEM_FENCE);
  }
  if (lane == 0) maximum[0] = partial[0];
}

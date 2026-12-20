#pragma OPENCL FP_CONTRACT OFF
__attribute__((intel_reqd_sub_group_size(8)))
kernel void asr_mel_scale(global float* mel, global const float* maximum, uint count) {
  const size_t id = get_global_id(0);
  if (id < count) mel[id] = (fmax(mel[id], maximum[0] - 8.f) + 4.f) * 0.25f;
}

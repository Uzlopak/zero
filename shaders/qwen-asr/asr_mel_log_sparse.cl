#pragma OPENCL FP_CONTRACT OFF
__attribute__((intel_reqd_sub_group_size(8)))
kernel void asr_mel_log_sparse(global const float* power, global const float* filters,
                                global const uint2* ranges, global const float* taps,
                                global const uint* flags, global float* mel, uint frames) {
  const size_t frame = get_global_id(0), channel = get_global_id(1);
  if (frame >= frames || channel >= 128) return;
  float value = 0.f;
  if (flags[frame]) {
    const uint2 range = ranges[channel];
    for (uint i = 0; i < range.y; ++i)
      value += power[frame * 201 + range.x + i] * taps[channel * 9 + i];
  } else {
    for (uint bin = 0; bin < 201; ++bin)
      value += power[frame * 201 + bin] * filters[bin * 128 + channel];
  }
  mel[channel * frames + frame] = log10(fmax(value, 1.e-10f));
}

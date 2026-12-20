__attribute__((intel_reqd_sub_group_size(8)))
kernel void asr_mel_validate(global const float* power, global uint* flags, uint frames) {
  const size_t frame = get_global_id(0);
  if (frame >= frames) return;
  uint safe = 1;
  for (uint bin = 0; bin < 201; ++bin) {
    const float value = power[frame * 201 + bin];
    const uint bits = as_uint(value);
    if ((bits & 0x80000000u) || (bits & 0x7f800000u) == 0x7f800000u || value > 160000.f) safe = 0;
  }
  flags[frame] = safe;
}

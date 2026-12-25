// One work item per interleaved frame. The host supplies 16 kHz PCM16.
__attribute__((intel_reqd_sub_group_size(8)))
kernel void asr_pcm16_to_f32(global const short* input, global float* output,
                             uint frames, uint channels) {
  const uint i = get_global_id(0);
  if (i >= frames) return;
  int value = input[i * channels];
  if (channels == 2) value += input[i * channels + 1];
  output[i] = convert_float(value) * (channels == 2 ? (1.0f / 65536.0f) : (1.0f / 32768.0f));
}

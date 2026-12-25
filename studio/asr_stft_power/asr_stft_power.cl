#pragma OPENCL FP_CONTRACT OFF
__attribute__((intel_reqd_sub_group_size(8)))
kernel void asr_stft_power(global const float* wave, global const float* hann,
                           global const float2* twiddles, global float* power,
                           uint samples, uint frames) {
  const uint frame = get_group_id(1), bin = get_local_id(0);
  local float staged[400];
  for (uint j = bin; j < 400; j += get_local_size(0)) {
    long source = (long)frame * 160 + j - 200;
    if (source < 0) source = -source;
    if (source >= samples) source = 2L * ((long)samples - 1) - source;
    staged[j] = wave[source] * hann[j];
  }
  barrier(CLK_LOCAL_MEM_FENCE);
  if (frame >= frames || bin >= 201) return;
  const size_t id = (size_t)frame * 201 + bin;
  float real = 0.f, imag = 0.f;
  for (uint j = 0; j < 400; ++j) {
    const float x = staged[j];
    const float2 w = twiddles[j * 201 + bin];
    real += x * w.x;
    imag += x * w.y;
  }
  power[id] = real * real + imag * imag;
}

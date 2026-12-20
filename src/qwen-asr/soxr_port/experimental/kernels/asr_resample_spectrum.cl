// Derived from the PFFFT spectrum convolution used by libsoxr 0.1.3-28-g88eeb1a.
// Copyright (c) 2013 Julien Pommier; FFTPACK copyright (c) 2004 UCAR.
// See src/qwen-asr/soxr_port/PFFFT-FFTPACK-NOTICE.
#pragma OPENCL FP_CONTRACT OFF
__attribute__((intel_reqd_sub_group_size(8)))
kernel void asr_resample_spectrum(global const float* input, global const float* filter,
                                  global float* output, uint blocks) {
  const size_t id = get_global_id(0);
  if (id >= (size_t)blocks * 1024) return;
  const size_t block = id / 1024, lane = id % 1024;
  const size_t offset = (lane / 4) * 8 + lane % 4;
  const size_t i = block * 2048 + offset;
  const float ar = input[i], ai = input[i + 4];
  const float br = filter[offset], bi = filter[offset + 4];
  if (lane == 0) {
    output[i] = ar * br;
    output[i + 4] = ai * bi;
  } else {
    const float tmp = ar * bi;
    const float real = ar * br - ai * bi;
    const float imag = ai * br + tmp;
    output[i] = real;
    output[i + 4] = imag;
  }
}

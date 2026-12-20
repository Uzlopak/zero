// Derived from PFFFT radf4_ps, libsoxr 0.1.3-28-g88eeb1a.
// Copyright (c) 2013 Julien Pommier; FFTPACK copyright (c) 2004 UCAR.
// See src/qwen-asr/soxr_port/PFFFT-FFTPACK-NOTICE.
#pragma OPENCL FP_CONTRACT OFF
__attribute__((intel_reqd_sub_group_size(8)))
kernel void asr_resample_radf4_first(global const float* input, global float* output, uint blocks) {
  const size_t id = get_global_id(0);
  if (id >= (size_t)blocks * 512) return;
  const size_t block = id / 512, lane = id % 512;
  const size_t k = lane / 4, component = lane % 4, base = block * 2048;
  const float a0 = input[base + (k + 0 * 128) * 4 + component];
  const float a1 = input[base + (k + 1 * 128) * 4 + component];
  const float a2 = input[base + (k + 2 * 128) * 4 + component];
  const float a3 = input[base + (k + 3 * 128) * 4 + component];
  const float tr1 = a1 + a3, tr2 = a0 + a2;
  output[base + (4 * k + 1) * 4 + component] = a0 - a2;
  output[base + (4 * k + 2) * 4 + component] = a3 - a1;
  output[base + (4 * k + 0) * 4 + component] = tr1 + tr2;
  output[base + (4 * k + 3) * 4 + component] = tr2 - tr1;
}

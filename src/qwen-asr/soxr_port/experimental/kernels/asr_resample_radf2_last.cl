// Derived from PFFFT radf2_ps, libsoxr 0.1.3-28-g88eeb1a.
// Copyright (c) 2013 Julien Pommier; FFTPACK copyright (c) 2004 UCAR.
// See src/qwen-asr/soxr_port/PFFFT-FFTPACK-NOTICE.
#pragma OPENCL FP_CONTRACT OFF
#define IN(v) input[base + (size_t)(v) * 4 + component]
#define OUT(v,x) output[base + (size_t)(v) * 4 + component] = (x)
__attribute__((intel_reqd_sub_group_size(8)))
kernel void asr_resample_radf2_last(global const float* input, global const float* twiddle,
                                     global float* output, uint blocks) {
  const size_t id = get_global_id(0);
  if (id >= (size_t)blocks * 516) return;
  const size_t block = id / 516;
  const uint lane = id % 516, component = lane % 4, kind = lane / 4;
  const size_t base = block * 2048, coeff = block * 512;
  if (kind == 0) {
    const float a = IN(0), b = IN(256);
    OUT(0, a + b); OUT(511, a - b);
  } else if (kind == 128) {
    OUT(256, -1.f * IN(511)); OUT(255, IN(255));
  } else {
    const uint i = kind * 2;
    float tr2 = IN(i - 1 + 256), ti2 = IN(i + 256);
    const float br = IN(i - 1), bi = IN(i);
    const float wr = twiddle[coeff + i - 2], wi = twiddle[coeff + i - 1];
    const float tmp = tr2 * wi;
    tr2 = tr2 * wr + ti2 * wi;
    ti2 = ti2 * wr - tmp;
    OUT(i, bi + ti2); OUT(512 - i, ti2 - bi);
    OUT(i - 1, br + tr2); OUT(511 - i, br - tr2);
  }
}

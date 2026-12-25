// ze-options:
// The DiT's row operations on FP32 [m][w], a subgroup of 8 per row. p is a parameter vector read from `offset`.
//   0: LayerNorm (eps 1e-6, no weights) times 1 + p       1: RMS norm (eps 1e-6) times 1 + p
//   2: SiLU                                               3: GELU, tanh form
//   4: y += tanh(p) x                                     5: y += p[0] x (the Euler step)
//   6: planar [w][m] to rows                              7: rows to planar
//   9: RMS norm (eps 1e-6) times p                     10: y += x
//   8: the timestep embedding [cos(t f_j)..., sin(t f_j)...] of t = 1000 p[0], f_j = 10000^(-2j/w)
// w is a multiple of 8. Grid (m). Stateful addressing.
#pragma OPENCL EXTENSION cl_intel_subgroups : enable
__attribute__((intel_reqd_sub_group_size(8), reqd_work_group_size(8, 1, 1)))
kernel void dit_rows(global const float* restrict x, global const float* restrict p, global float* restrict y,
                     uint m, uint w, uint mode, uint offset) {
  const uint row = get_group_id(0), lane = get_sub_group_local_id();
  const size_t at = (size_t)row * w;
  global const float* param = p + offset;
  float mean = 0.0f, factor = 1.0f;
  if (mode < 2 || mode == 9) {
    float sum = 0.0f;
    if (mode == 0) {
      for (uint i = lane; i < w; i += 8) sum += x[at + i];
      mean = sub_group_reduce_add(sum) / (float)w;
    }
    sum = 0.0f;
    for (uint i = lane; i < w; i += 8) sum += (x[at + i] - mean) * (x[at + i] - mean);
    factor = rsqrt(sub_group_reduce_add(sum) / (float)w + 1e-6f);
  }
  for (uint i = lane; i < w; i += 8) {
    if (mode < 2) y[at + i] = (x[at + i] - mean) * factor * (1.0f + param[i]);
    else if (mode == 9) y[at + i] = x[at + i] * factor * param[i];
    else if (mode == 10) y[at + i] += x[at + i];
    else if (mode == 2) y[at + i] = x[at + i] / (1.0f + exp(-x[at + i]));
    else if (mode == 3) {
      const float v = x[at + i];
      y[at + i] = 0.5f * v * (1.0f + tanh(0.79788456080286535588f * v * (1.0f + 0.044715f * v * v)));
    } else if (mode == 4) y[at + i] += tanh(param[i]) * x[at + i];
    else if (mode == 5) y[at + i] += param[0] * x[at + i];
    else if (mode == 6) y[at + i] = x[(size_t)i * m + row];
    else if (mode == 7) y[(size_t)i * m + row] = x[at + i];
    else {
      const uint half_width = w / 2, j = i % half_width;
      const float angle = 1000.0f * param[0] * exp(-9.210340371976184f * (float)j / (float)half_width);
      y[at + i] = i < half_width ? cos(angle) : sin(angle);
    }
  }
}

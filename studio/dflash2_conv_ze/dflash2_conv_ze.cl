// DFlash 2's two-sided dynamic convolution over a block's rows:
//   out[t][c] = sum_{k < kernel, k <= t} (base[side][k][c] + dynamic[t][side*kernel*groups + k*groups + c/group]) * x[t-k][c]
// x and out rows x hidden, dynamic rows x (2*kernel*groups), base 2 x kernel x hidden, all FP32. Grid (hidden / 128, rows).
__attribute__((intel_reqd_sub_group_size(8), reqd_work_group_size(128, 1, 1)))
kernel void dflash2_conv_ze(global const float* x, global const float* dynamic, global const float* base, global float* out,
                            uint hidden, uint kernel_size, uint group, uint side) {
  const uint c = get_global_id(0), t = get_group_id(1);
  const uint groups = hidden / group, width = 2 * kernel_size * groups;
  float sum = 0.0f;
  for (uint k = 0; k < kernel_size && k <= t; ++k)
    sum += (base[(side * kernel_size + k) * hidden + c] + dynamic[t * width + side * kernel_size * groups + k * groups + c / group]) *
           x[(t - k) * hidden + c];
  out[t * hidden + c] = sum;
}

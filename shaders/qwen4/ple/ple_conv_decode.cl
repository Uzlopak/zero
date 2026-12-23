// The engram's dilated depthwise causal convolution then SiLU, added with the gated value into the
// residual: residual[c] += gated[c] + silu(sum of taps). history: [(taps-1)*dilation][channels], oldest
// first; it shifts by one row and receives this token's normed input. weights: [channels][taps].
__attribute__((intel_reqd_sub_group_size(8), reqd_work_group_size(128, 1, 1)))
kernel void ple_conv_decode(global const float* normed, global const float* gated, global const float* weights,
                     global float* history, global float* residual, uint channels, uint taps, uint dilation) {
  const uint c = get_global_id(0);
  if (c >= channels) return;
  const uint rows = (taps - 1) * dilation;
  const float input = normed[c];
  float sum = weights[c * taps + taps - 1] * input;
  #pragma nounroll
  for (uint k = 0; k + 1 < taps; ++k)
    sum += weights[c * taps + k] * history[(rows - (taps - 1 - k) * dilation) * channels + c];
  residual[c] += gated[c] + sum / (1.0f + exp(-sum));
  #pragma nounroll
  for (uint r = 0; r + 1 < rows; ++r) history[r * channels + c] = history[(r + 1) * channels + c];
  history[(rows - 1) * channels + c] = input;
}

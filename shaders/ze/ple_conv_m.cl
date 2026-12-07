// ple_conv over m tokens (the verify trunk) without writing the history (ple_accept commits the accepted
// tokens). The engram's dilated depthwise causal convolution then SiLU, added with the gated value into the
// residual: residual[t][c] += gated[t][c] + silu(sum of taps). history: [(taps-1)*dilation][channels], oldest
// first; one-token decoding shifts it by a row per token and appends that token's normed input. So token t
// reads row j of E, the history followed by the normed inputs of tokens 0..t-1, at j + t: the same values in
// the same order as ple_conv, so each token's residual is bit-identical. weights: [channels][taps]; normed,
// gated: m rows of channels; residual: m rows of channels. One work-item per channel.
__attribute__((intel_reqd_sub_group_size(8), reqd_work_group_size(128, 1, 1)))
kernel void ple_conv_m(global const float* normed, global const float* gated, global const float* weights,
                       global const float* history, global float* residual, uint channels, uint taps, uint dilation,
                       uint m) {
  const uint c = get_global_id(0);
  if (c >= channels) return;
  const uint rows = (taps - 1) * dilation;
  #pragma nounroll
  for (uint t = 0; t < m; ++t) {
    const float input = normed[(size_t)t * channels + c];
    float sum = weights[c * taps + taps - 1] * input;
    #pragma nounroll
    for (uint k = 0; k + 1 < taps; ++k) {
      const uint at = rows - (taps - 1 - k) * dilation + t;
      const float past = at < rows ? history[(size_t)at * channels + c] : normed[(size_t)(at - rows) * channels + c];
      sum += weights[c * taps + k] * past;
    }
    residual[(size_t)t * channels + c] += gated[(size_t)t * channels + c] + sum / (1.0f + exp(-sum));
  }
}

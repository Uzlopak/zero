// ple_conv_decode over m tokens without writing the history (ple_accept commits the accepted tokens). The engram's
// dilated depthwise causal convolution then SiLU, added with the gated value into the residual:
// residual[t][c] += gated[t][c] + silu(sum of taps). history: [(taps-1)*dilation][channels], oldest first;
// one-token decoding shifts it by a row per token and appends that token's normed input. So token t reads row
// j of E, the history followed by the normed inputs of tokens 0..t-1, at j + t: the same values in the same
// order as ple_conv_decode, so each token's residual is bit-identical. weights: [channels][taps]; normed, gated,
// residual: m rows of channels. Grid (channels / 256, m): a group is 256 channels of one token, a thread 16.
// channels must be a multiple of 256.
__attribute__((intel_reqd_sub_group_size(8), reqd_work_group_size(128, 1, 1)))
kernel void ple_conv_batch(global const float* normed, global const float* gated, global const float* weights,
                       global const float* history, global float* residual, uint channels, uint taps, uint dilation,
                       uint m) {
  const uint t = get_group_id(1), rows = (taps - 1) * dilation;
  const uint first = get_group_id(0) * 256 + get_sub_group_id() * 16 + get_sub_group_local_id();
  if (first >= channels || t >= m || !taps) return;
  const size_t row = (size_t)t * channels;
  for (uint c = first; c < first + 16; c += 8) {
    global const float* w = weights + (size_t)c * taps;
    float sum = w[taps - 1] * normed[row + c];
    // Tap k reads row at = k * dilation + t of the history followed by the normed inputs.
    uint at = t;
    #pragma nounroll
    for (uint k = 0; k + 1 < taps; ++k, at += dilation) {
      const float past = at < rows ? history[(size_t)at * channels + c] : normed[(size_t)(at - rows) * channels + c];
      sum += w[k] * past;
    }
    residual[row + c] += gated[row + c] + sum / (1.0f + exp(-sum));
  }
}

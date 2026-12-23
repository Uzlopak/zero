// Commits the first step.tokens = n tokens of a ple_conv_batch run to the engram history: as n ple_conv_decode calls
// would, it shifts the history [(taps-1)*dilation][channels] by n rows and appends those tokens' normed
// inputs (normed: [token][channels]). Row r takes row r + n of E, the history followed by the inputs; r + n
// > r, so reading ahead in place sees rows not yet rewritten. One work-item per channel.
__attribute__((intel_reqd_sub_group_size(8), reqd_work_group_size(128, 1, 1)))
kernel void ple_accept(global const float* normed, global float* history, global const uint* step, uint channels,
                       uint taps, uint dilation) {
  const uint c = get_global_id(0);
  if (c >= channels) return;
  const uint rows = (taps - 1) * dilation, n = step[1];
  if ((int)rows <= 0 || !n) return;  // signed: no taps give -dilation rows
  #pragma nounroll
  for (uint r = 0; r < rows; ++r) {
    const uint at = r + n;
    history[(size_t)r * channels + c] = at < rows ? history[(size_t)at * channels + c] : normed[(size_t)(at - rows) * channels + c];
  }
}

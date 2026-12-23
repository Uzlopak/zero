// What `ple_conv_decode` computes for one token: the engram's dilated causal depthwise convolution, SiLU, and the gated
// value added to the residual. With rows = (taps - 1) * dilation and history row k * dilation (oldest first):
//   sum = w[taps - 1] * normed[c]; then for k < taps - 1 in order: sum = fma(w[k], history[k * dilation][c], sum)
//   residual[c] = residual[c] + (gated[c] + sum / (1 + exp(-sum)))
//   history rows shift up by one; the last row becomes normed[c].
// The outputs are residual then history, in that order. The GPU computes SiLU with approximate functions; the
// reference uses std::exp.
#include "studio/reference.hpp"
#include <cmath>
#include <cstring>

namespace zero {
namespace {
float load(const std::vector<char>& bytes, size_t index) {
  float f;
  std::memcpy(&f, bytes.data() + index * 4, 4);
  return f;
}

void store(std::vector<char>& bytes, size_t index, float value) { std::memcpy(bytes.data() + index * 4, &value, 4); }
}  // namespace

Result<std::vector<char>> studio_reference_ple_conv_decode(const StudioCase& spec, const StudioBytes& inputs) {
  const auto& args = spec.stages.front().args;
  if (args.size() != 8 || spec.outputs.size() != 2 || spec.outputs[0] != args[4] || spec.outputs[1] != args[3])
    return failure("studio: ple_conv_decode takes normed, gated, weights, history, residual, channels, taps, dilation and outputs residual, history");
  const auto find = [&](const std::string& name) -> const std::vector<char>* {
    const auto it = inputs.find(name);
    return it == inputs.end() ? nullptr : &it->second;
  };
  const auto normed = find(args[0]), gated = find(args[1]), weights = find(args[2]), history = find(args[3]),
             residual = find(args[4]);
  if (!normed || !gated || !weights || !history || !residual)
    return failure("studio: ple_conv_decode needs normed, gated, weights, history and residual as inputs");
  ZERO_ASSIGN(channels, parse_number<uint32_t>(args[5], "channels"));
  ZERO_ASSIGN(taps, parse_number<uint32_t>(args[6], "taps"));
  ZERO_ASSIGN(dilation, parse_number<uint32_t>(args[7], "dilation"));
  if (taps < 2 || dilation == 0) return failure("studio: ple_conv_decode needs taps >= 2 and dilation >= 1");
  const size_t rows = size_t(taps - 1) * dilation;
  const size_t live = size_t(channels) * 4;
  size_t residual_size = 0, history_size = 0;
  for (const auto& buffer : spec.buffers) {
    if (buffer.name == spec.outputs[0]) residual_size = buffer.bytes;
    if (buffer.name == spec.outputs[1]) history_size = buffer.bytes;
  }
  if (spec.elements != channels || live > residual_size || live > normed->size() || live > gated->size() ||
      residual->size() != residual_size || history->size() != history_size ||
      size_t(taps) * channels * 4 > weights->size() || rows * channels * 4 > history_size)
    return failure("studio: ple_conv_decode needs elements = channels, within its buffers");

  std::vector<char> out_residual = *residual, out_history = *history;
  for (uint32_t c = 0; c < channels; ++c) {
    const float x = load(*normed, c);
    float sum = load(*weights, size_t(c) * taps + taps - 1) * x;
    for (uint32_t k = 0; k + 1 < taps; ++k)
      sum = std::fma(load(*weights, size_t(c) * taps + k), load(*history, size_t(k) * dilation * channels + c), sum);
    const float silu = sum / (1.f + std::exp(-sum));
    store(out_residual, c, load(*residual, c) + (load(*gated, c) + silu));
    for (size_t r = 0; r + 1 < rows; ++r)
      store(out_history, r * channels + c, load(*history, (r + 1) * channels + c));
    store(out_history, (rows - 1) * channels + c, x);
  }
  out_residual.insert(out_residual.end(), out_history.begin(), out_history.end());
  return out_residual;
}
}  // namespace zero

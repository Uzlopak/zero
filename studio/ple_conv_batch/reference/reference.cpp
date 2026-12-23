// What `ple_conv_batch` computes: the engram convolution of m tokens, with the kernel's float order. For token t and
// channel c, with rows = (taps - 1) * dilation and the tap k at history row or normed row at = k * dilation + t:
//   sum = w[taps - 1] * normed[t][c]; then for k < taps - 1 in order: sum = fma(tap_k, w[k], sum)
//   residual[t][c] = before + (gated[t][c] + sum / (1 + exp(-sum)))
// where tap_k is history[at][c] when at < rows, else normed[at - rows][c]. Only residual is written; the history
// is read. The GPU computes the SiLU with approximate functions; the reference uses std::exp.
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

float silu(float x) { return x / (1.f + std::exp(-x)); }
}  // namespace

Result<std::vector<char>> studio_reference_ple_conv_batch(const StudioCase& spec, const StudioBytes& inputs) {
  const auto& args = spec.stages.front().args;
  if (args.size() != 9 || spec.outputs.size() != 1 || spec.outputs[0] != args[4])
    return failure("studio: ple_conv_batch takes normed, gated, weights, history, residual, channels, taps, dilation, m and outputs residual");
  const auto find = [&](const std::string& name) -> const std::vector<char>* {
    const auto it = inputs.find(name);
    return it == inputs.end() ? nullptr : &it->second;
  };
  const auto normed = find(args[0]), gated = find(args[1]), weights = find(args[2]), history = find(args[3]),
             before = find(args[4]);
  if (!normed || !gated || !weights || !history || !before)
    return failure("studio: ple_conv_batch needs normed, gated, weights, history and residual as inputs");
  ZERO_ASSIGN(channels, parse_number<uint32_t>(args[5], "channels"));
  ZERO_ASSIGN(taps, parse_number<uint32_t>(args[6], "taps"));
  ZERO_ASSIGN(dilation, parse_number<uint32_t>(args[7], "dilation"));
  ZERO_ASSIGN(m, parse_number<uint32_t>(args[8], "m"));
  if (taps == 0) return failure("studio: ple_conv_batch needs taps >= 1");
  const size_t rows = size_t(taps - 1) * dilation;
  const size_t live = size_t(m) * channels;
  size_t size = 0;
  for (const auto& buffer : spec.buffers)
    if (buffer.name == spec.outputs[0]) size = buffer.bytes;
  if (spec.elements != live || live * 4 > size || live * 4 > normed->size() || live * 4 > gated->size() ||
      before->size() != size || size_t(taps) * channels * 4 > weights->size() ||
      rows * channels * 4 > history->size())
    return failure("studio: ple_conv_batch needs elements = m * channels, within its buffers");
  // residual is also an input, so the bytes past the m tokens keep their filled values.
  std::vector<char> out = *before;
  for (uint32_t t = 0; t < m; ++t)
    for (uint32_t c = 0; c < channels; ++c) {
      const size_t at_out = (size_t(t) * channels + c);
      const float last = load(*weights, size_t(c) * taps + taps - 1);
      float sum = last * load(*normed, at_out);
      for (uint32_t k = 0; k + 1 < taps; ++k) {
        const size_t at = size_t(k) * dilation + t;
        const float tap = at < rows ? load(*history, at * channels + c) : load(*normed, (at - rows) * channels + c);
        sum = std::fma(tap, load(*weights, size_t(c) * taps + k), sum);
      }
      const float y = load(*before, at_out) + (load(*gated, at_out) + silu(sum));
      std::memcpy(out.data() + at_out * 4, &y, 4);
    }
  return out;
}
}  // namespace zero

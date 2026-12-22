// What `conv` computes (shaders/qwen4/deltanet/conv.cl), with the kernel's order of float operations: per channel c of
// heads * 128 and token t < step[1], the window is the three past inputs of c, oldest first, then x[t][c]; acc is
// w3 * x, then fma(w2, p2, acc), fma(w1, p1, acc), fma(w0, p0, acc). y = SiLU(acc) = acc / (1 + exp(-acc)), the plain
// definition. Heads below `extra` are divided by sqrt(eps + sum of squares), the sum in sum16 order over 16-lane groups,
// the eight groups added to eps in order. history holds the last three inputs per channel, unless flags bit 1 defers the
// write, then the input history stays.
#include "studio/reference.hpp"
#include <cmath>
#include <cstdint>
#include <cstring>

namespace zero {
namespace {
float float_at(const std::vector<char>& bytes, size_t index) {
  float value;
  std::memcpy(&value, bytes.data() + index * 4, 4);
  return value;
}

// The sum of 16 lanes in the kernel's sum16 order.
float sum16(const float* a) {
  const float low = ((a[0] + a[1]) + (a[2] + a[3])) + ((a[4] + a[5]) + (a[6] + a[7]));
  return low + (((a[8] + a[9]) + (a[10] + a[11])) + ((a[12] + a[13]) + (a[14] + a[15])));
}
}  // namespace

Result<std::vector<char>> studio_reference_conv(const StudioCase& spec, const StudioBytes& inputs) {
  const auto& args = spec.stages.front().args;
  if (args.size() != 8 || spec.outputs.size() != 2 || spec.outputs[0] != args[2] || spec.outputs[1] != args[3])
    return failure("studio: conv takes x, w, y, history, step, heads, extra, flags and outputs y, history");
  const auto x = inputs.find(args[0]), w = inputs.find(args[1]), history = inputs.find(args[3]), step = inputs.find(args[4]);
  if (x == inputs.end() || w == inputs.end() || history == inputs.end() || step == inputs.end() || step->second.size() < 12)
    return failure("studio: conv needs x, w, history and step as inputs");
  ZERO_ASSIGN(heads, parse_number<uint32_t>(args[5], "heads"));
  ZERO_ASSIGN(extra, parse_number<uint32_t>(args[6], "extra"));
  ZERO_ASSIGN(flags, parse_number<uint32_t>(args[7], "flags"));
  uint32_t tokens;
  float epsilon;
  std::memcpy(&tokens, step->second.data() + 4, 4);
  std::memcpy(&epsilon, step->second.data() + 8, 4);
  size_t y_size = 0, history_size = 0;
  for (const auto& buffer : spec.buffers) {
    if (buffer.name == args[2]) y_size = buffer.bytes;
    if (buffer.name == args[3]) history_size = buffer.bytes;
  }
  const size_t channels = size_t(heads) * 128, live = size_t(tokens) * channels;
  if (live != spec.elements || live * 4 > y_size || live * 4 > x->second.size())
    return failure("studio: conv needs elements = step[1] * heads * 128, within x and y");
  if (channels * 16 > w->second.size() || channels * 12 > history->second.size() || channels * 12 > history_size)
    return failure("studio: conv needs w of 16 bytes and history of 12 bytes per channel");

  std::vector<char> y(y_size, 0);
  // The kernel's output history starts as the input, which the harness restores, and is overwritten unless deferred.
  std::vector<char> state = history->second;
  state.resize(history_size, 0);
  std::vector<float> past(channels * 3);
  for (size_t i = 0; i < past.size(); ++i) past[i] = float_at(history->second, i);

  std::vector<float> mixed(channels);
  for (size_t t = 0; t < tokens; ++t) {
    for (size_t c = 0; c < channels; ++c) {
      const float value = float_at(x->second, t * channels + c);
      float* p = &past[3 * c];
      const float w0 = float_at(w->second, 4 * c), w1 = float_at(w->second, 4 * c + 1);
      const float w2 = float_at(w->second, 4 * c + 2), w3 = float_at(w->second, 4 * c + 3);
      float acc = value * w3;
      acc = std::fma(w2, p[2], acc);
      acc = std::fma(w1, p[1], acc);
      acc = std::fma(w0, p[0], acc);
      mixed[c] = acc / (1.f + std::exp(-acc));
      p[0] = p[1];
      p[1] = p[2];
      p[2] = value;
    }
    for (uint32_t head = 0; head < extra && head < heads; ++head) {
      const size_t base = size_t(head) * 128;
      float total = epsilon;
      for (size_t group = 0; group < 8; ++group) {
        float lanes[16];
        for (size_t l = 0; l < 16; ++l) {
          const float v = mixed[base + group * 16 + l];
          lanes[l] = v * v;
        }
        total += sum16(lanes);
      }
      const float root = std::sqrt(total);
      for (size_t c = 0; c < 128; ++c) mixed[base + c] = mixed[base + c] / root;
    }
    for (size_t c = 0; c < channels; ++c) {
      const float v = mixed[c];
      std::memcpy(y.data() + (t * channels + c) * 4, &v, 4);
    }
  }
  if (!(flags & 2))
    for (size_t i = 0; i < channels * 3; ++i) std::memcpy(state.data() + i * 4, &past[i], 4);
  std::vector<char> out = std::move(y);
  out.insert(out.end(), state.begin(), state.end());
  return out;
}
}  // namespace zero

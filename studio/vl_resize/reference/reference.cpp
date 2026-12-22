// What `vl_resize` computes: one output byte per element i < 3 * out_w * out_h (channel c, column x, row y).
// The byte is a 1-D filter along x (or along y when vertical): the output coordinate o selects a run of taps
// starting at bounds[2o] with bounds[2o+1] taps, both clamped to the source extent and to coefficient_stride,
// and coefficients weights[o * coefficient_stride + j]. The sum starts at 2^21 (rounding), is accumulated in
// 32-bit two's complement, shifted right by 22 with sign, and saturated to 0..255. Bytes past the grid stay zero.
#include "studio/reference.hpp"
#include <algorithm>
#include <bit>
#include <cstring>

namespace zero {
namespace {
int64_t signed_word(const std::vector<char>& bytes, size_t index) {
  uint32_t value;
  std::memcpy(&value, bytes.data() + index * 4, 4);
  return std::bit_cast<int32_t>(value);
}
}

Result<std::vector<char>> studio_reference_vl_resize(const StudioCase& spec, const StudioBytes& inputs) {
  const auto& args = spec.stages.front().args;
  if (args.size() != 12 || spec.outputs.size() != 1)
    return failure("studio: vl_resize takes src, dst, bounds, weights, in_w, in_h, out_w, out_h, src_stride, channels, coefficient_stride, vertical and outputs dst");
  const auto src = inputs.find(args[0]), bounds = inputs.find(args[2]), weights = inputs.find(args[3]);
  if (src == inputs.end() || bounds == inputs.end() || weights == inputs.end())
    return failure("studio: vl_resize needs src, bounds and weights as inputs");
  ZERO_ASSIGN(in_w, parse_number<uint64_t>(args[4], "in_w"));
  ZERO_ASSIGN(in_h, parse_number<uint64_t>(args[5], "in_h"));
  ZERO_ASSIGN(out_w, parse_number<uint64_t>(args[6], "out_w"));
  ZERO_ASSIGN(out_h, parse_number<uint64_t>(args[7], "out_h"));
  ZERO_ASSIGN(stride, parse_number<uint64_t>(args[8], "src_stride"));
  ZERO_ASSIGN(channels, parse_number<uint64_t>(args[9], "channels"));
  ZERO_ASSIGN(taps, parse_number<uint64_t>(args[10], "coefficient_stride"));
  ZERO_ASSIGN(vertical_flag, parse_number<uint64_t>(args[11], "vertical"));
  const bool vertical = vertical_flag != 0;
  if (channels != 3 && channels != 4) return failure("studio: vl_resize takes 3 or 4 channels");
  if (!in_w || !in_h || !out_w || !out_h || !taps || stride < in_w * channels)
    return failure("studio: vl_resize needs a non-empty grid and src_stride >= in_w * channels");
  if (vertical ? in_w != out_w : in_h != out_h)
    return failure("studio: vl_resize keeps the other axis's size");
  const uint64_t axis_count = vertical ? out_h : out_w;
  const uint64_t axis_size = vertical ? in_h : in_w;
  const uint64_t elements = 3 * out_w * out_h;
  size_t out_size = 0;
  for (const auto& buffer : spec.buffers) if (buffer.name == spec.outputs[0]) out_size = buffer.bytes;
  const uint64_t src_need = (in_h - 1) * stride + in_w * channels;
  if (elements != spec.elements || elements > out_size || src_need > src->second.size() ||
      2 * axis_count * 4 > bounds->second.size() || axis_count * taps * 4 > weights->second.size())
    return failure("studio: vl_resize needs elements = 3 * out_w * out_h, and buffers that hold the grid");

  std::vector<char> out(out_size, 0);
  for (uint64_t i = 0; i < elements; ++i) {
    const uint64_t c = i % 3, x = (i / 3) % out_w, y = i / (3 * out_w);
    const uint64_t o = vertical ? y : x;
    const uint64_t first = uint64_t(std::clamp<int64_t>(signed_word(bounds->second, 2 * o), 0, int64_t(axis_size)));
    const uint64_t count = uint64_t(std::clamp<int64_t>(signed_word(bounds->second, 2 * o + 1), 0,
                                                       int64_t(std::min(taps, axis_size - first))));
    uint32_t acc = 1u << 21;
    for (uint64_t j = 0; j < count; ++j) {
      const uint64_t pos = first + j;
      const uint64_t offset = vertical ? pos * stride + x * channels + c : y * stride + pos * channels + c;
      const uint32_t sample = static_cast<uint8_t>(src->second[offset]);
      acc += sample * uint32_t(signed_word(weights->second, o * taps + j));
    }
    const int64_t value = std::bit_cast<int32_t>(acc) >> 22;
    out[i] = static_cast<char>(std::clamp<int64_t>(value, 0, 255));
  }
  return out;
}
}

// What `screen_pair` computes: the 2-bit draft screen of n rows against two activations, x and xb.
// Layout (see src/format/screen_codec.hpp and src/layers/screen.hpp): a row's 2-bit codes and FP16 step are
// per 32-channel block b, at group (tile, b, lane) = (tile * blocks + b) * 16 + lane, tile = row / 16, lane = row % 16.
// Channel w of a block holds code (codes[w / 16] >> ((w % 4) * 8 + (w % 16 / 4) * 2)) & 3, which stands for
// level 2 * code - 3 half steps. An activation of 32 channels is one FP32 scale (word b) then eight words: channel
// w is byte (w % 16) / 4 of word 4 * (w / 16) + w % 4 of the block's eight. Each row's approximate value sums,
// block by block, the integer dot of levels and int8 values times step / 2 times scale, in FP32 with one fma per block.
// Gate: with gated != 0, y is written only if gate_a's first word is nonzero, yb only if gate_b's is.
#include "studio/reference.hpp"
#include <bit>
#include <cmath>
#include <cstdint>
#include <cstring>
#include <stdfloat>
#include <vector>

namespace zero {
namespace {
uint32_t word_at(const std::vector<char>& bytes, size_t index) {
  uint32_t value;
  std::memcpy(&value, bytes.data() + index * 4, 4);
  return value;
}

uint16_t half_at(const std::vector<char>& bytes, size_t index) {
  uint16_t value;
  std::memcpy(&value, bytes.data() + index * 2, 2);
  return value;
}

float screen_row(const std::vector<char>& codes, const std::vector<char>& steps, const std::vector<char>& x,
                 size_t blocks, size_t row) {
  const size_t tile = row / 16, lane = row % 16;
  float sum = 0.f;
  for (size_t b = 0; b < blocks; ++b) {
    const size_t group = (tile * blocks + b) * 16 + lane;
    const uint32_t code_words[2] = {word_at(codes, 2 * group), word_at(codes, 2 * group + 1)};
    const float step = static_cast<float>(std::bit_cast<std::float16_t>(half_at(steps, group)));
    const float scale = std::bit_cast<float>(word_at(x, b));
    int dot = 0;
    for (size_t w = 0; w < 32; ++w) {
      const uint32_t code = (code_words[w / 16] >> ((w % 4) * 8 + (w % 16 / 4) * 2)) & 3u;
      const int level = int(code) * 2 - 3;
      const uint32_t packed = word_at(x, blocks + 8 * b + 4 * (w / 16) + w % 4);
      const int value = std::bit_cast<int8_t>(static_cast<uint8_t>(packed >> (8 * (w % 16 / 4))));
      dot += level * value;
    }
    sum = std::fma(static_cast<float>(dot), 0.5f * step * scale, sum);
  }
  return sum;
}

size_t buffer_bytes(const StudioCase& spec, const std::string& name) {
  for (const auto& buffer : spec.buffers)
    if (buffer.name == name) return buffer.bytes;
  return 0;
}
}

Result<std::vector<char>> studio_reference_screen_pair(const StudioCase& spec, const StudioBytes& inputs) {
  const auto& args = spec.stages.front().args;
  if (args.size() != 13 || spec.outputs.size() != 2)
    return failure("studio: screen_pair takes x, codes, steps, y, k, n, xb, yb, gate_a, gate_b, gated, best, best_b and outputs y, yb");
  ZERO_ASSIGN(k, parse_number<uint32_t>(args[4], "k"));
  ZERO_ASSIGN(n, parse_number<uint32_t>(args[5], "n"));
  ZERO_ASSIGN(gated, parse_number<uint32_t>(args[10], "gated"));
  if (k == 0 || k % 32 != 0 || n == 0) return failure("studio: screen_pair needs k a multiple of 32 and n > 0");
  if (spec.elements != n) return failure("studio: screen_pair needs elements = n");
  const size_t blocks = k / 32, tiles = (n + 15) / 16;

  const auto find = [&](const std::string& name) -> const std::vector<char>* {
    const auto it = inputs.find(name);
    return it == inputs.end() ? nullptr : &it->second;
  };
  const auto *x = find(args[0]), *codes = find(args[1]), *steps = find(args[2]), *xb = find(args[6]);
  if (!x || !codes || !steps || !xb) return failure("studio: screen_pair needs x, codes, steps and xb as inputs");
  const auto *gate_a = find(args[8]), *gate_b = find(args[9]);
  const bool ungated = gated == 0;
  if (x->size() < 9 * blocks * 4 || xb->size() < 9 * blocks * 4 || codes->size() < tiles * blocks * 16 * 8 ||
      steps->size() < tiles * blocks * 16 * 2)
    return failure("studio: screen_pair buffers are too small for k and n");

  const size_t size_y = buffer_bytes(spec, spec.outputs[0]), size_yb = buffer_bytes(spec, spec.outputs[1]);
  if (size_y < size_t(n) * 4 || size_yb < size_t(n) * 4) return failure("studio: screen_pair outputs hold fewer than n rows");
  std::vector<char> y(size_y, 0), yb(size_yb, 0);
  const auto first_word_set = [](const std::vector<char>* gate) {
    return gate && gate->size() >= 4 && word_at(*gate, 0) != 0;
  };
  const bool left = ungated || first_word_set(gate_a);
  const bool right = ungated || first_word_set(gate_b);
  for (uint32_t r = 0; r < n; ++r) {
    if (left) {
      const float value = screen_row(*codes, *steps, *x, blocks, r);
      std::memcpy(y.data() + size_t(r) * 4, &value, 4);
    }
    if (right) {
      const float value = screen_row(*codes, *steps, *xb, blocks, r);
      std::memcpy(yb.data() + size_t(r) * 4, &value, 4);
    }
  }
  std::vector<char> out = std::move(y);
  out.insert(out.end(), yb.begin(), yb.end());
  return out;
}
}

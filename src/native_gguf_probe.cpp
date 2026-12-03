#include "gguf.hpp"
#include "model_moe_pack.hpp"
#include "native_expert.hpp"
#include "q8_codec.hpp"
#include "test_support.hpp"
#include <algorithm>
#include <array>
#include <bit>
#include <cmath>
#include <cstring>
#include <stdfloat>

using namespace zero;
namespace {
constexpr size_t width = 2304;
const GgufTensor& tensor(const GgufFile& file, std::string_view name, GgufType type) {
  const auto& tensors = file.tensors();
  const auto it = std::ranges::find(tensors, name, &GgufTensor::name);
  test_require(it != tensors.end() && it->type == type, name);
  return *it;
}

void compare(const SafeTensorsFile& source, const GgufFile& gguf, unsigned layer) {
  const std::string number = std::to_string(layer);
  const auto view = test_value(NativeExpertView::create(source, "model.llm.layers." + number + ".mlp.experts.w13_weight"));
  std::array<float, width> expected{}, decoded{};
  test_ok(view.decode_row(0, 0, expected));
  const bool nvfp4 = layer == 0;
  const auto prefix = "blk." + number + ".ffn_gate_up_exps";
  const auto& weights = tensor(gguf, prefix + ".weight", nvfp4 ? GgufType::NVFP4 : GgufType::Q8_0);
  test_require(weights.shape.size() == 3 && weights.shape[0] == width, "GGUF gate row dimensions");
  std::vector<uint8_t> row(nvfp4 ? width / 64 * 36 : test_value(q8_row_bytes(width)));
  test_require(row.size() <= weights.byte_size, "GGUF gate row size");
  test_ok(gguf.read_into(weights.byte_offset, row));
  if (nvfp4) {
    const auto& scale = tensor(gguf, prefix + ".scale", GgufType::F32);
    float outer;
    test_require(scale.byte_size >= sizeof(outer), "missing GGUF outer scale");
    test_ok(gguf.read_into(scale.byte_offset, {reinterpret_cast<uint8_t*>(&outer), sizeof(outer)}));
    constexpr size_t blocks = width / 64;
    // The production gate tile has four gate and four up rows. Place the real
    // gate row at column zero, then compare the permuted nibbles and K16 scales.
    std::vector<uint8_t> input(8 * row.size()), tile(input.size());
    std::ranges::copy(row, input.begin());
    pack_xmx_nvfp4(input, tile.data(), 4, blocks, 1, true);
    constexpr std::array<float, 8> levels{0, 0.5f, 1, 1.5f, 2, 3, 4, 6};
    for (size_t block = 0; block < blocks; ++block) {
      const auto* packed = tile.data() + block * 288;
      for (size_t panel = 0; panel < 4; ++panel) {
        const unsigned code = packed[panel];
        test_require(code < 127, "unexpected GGUF scale in the captured finite row");
        const int e = int(code >> 3u);
        const float factor = std::ldexp(float((code & 7u) + (e ? 8u : 0u)), e ? e - 10 : -9);
        for (size_t k = 0; k < 16; ++k) {
          const uint8_t byte = packed[32 + panel * 64 + k / 2];
          const unsigned nibble = (byte >> (4 * (k % 2))) & 15;
          decoded[block * 64 + panel * 16 + k] =
              (nibble & 8 ? -levels[nibble & 7] : levels[nibble & 7]) * factor * outer;
        }
      }
    }
  } else {
    test_ok(q8_decode_row(row, decoded));
  }
  double squared = 0, max_error = 0;
  for (size_t k = 0; k < width; ++k) {
    const double delta = std::abs(double(decoded[k]) - expected[k]);
    if (nvfp4) {
      test_require(delta == 0, "GGUF NVFP4 weight differs from native");
    } else {
      uint16_t bits;
      std::memcpy(&bits, row.data() + (k / 32) * 34, sizeof(bits));
      const double scale = std::abs(float(std::bit_cast<std::float16_t>(bits)));
      // For these normal scales the stored FP16 step can round by 2^-11
      // relative. Allow half an INT8 step plus that error at full scale.
      test_require(std::isfinite(delta) && delta <= scale * (0.5 + 128.0 / 2047.0),
                   "GGUF Q8 weight outside native requantization bound");
    }
    max_error = std::max(max_error, delta);
    squared += delta * delta;
  }
  std::cout << "layer=" << layer << " values=" << width << " max_abs=" << max_error
            << " rmse=" << std::sqrt(squared / width) << '\n';
}
}
int main(int argc, char** argv) {
  test_require(argc == 2, "usage: native_gguf_probe MODEL.gguf");
  auto native = test_value(SafeTensorsFile::open(ZERO_NATIVE_FIXTURE_DIR "expert-rows.safetensors"));
  auto gguf = test_value(GgufFile::open(argv[1]));
  compare(native, gguf, 0);
  compare(native, gguf, 20);
}

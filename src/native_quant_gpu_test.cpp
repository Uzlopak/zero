#include "native_expert.hpp"
#include "non_moe_gpu.hpp"
#include "test_support.hpp"

#include <algorithm>
#include <array>
#include <bit>
#include <cmath>
#include <cstring>
#include <limits>
#include <stdfloat>

using namespace zero;
namespace {
constexpr size_t rows = 8, columns = 8, depth = 32;

struct Activations {
  std::array<float, rows * depth> original{}, rounded{};
};

Activations prepare_input(Buffer& input, bool nvfp4) {
  Activations values;
  for (size_t i = 0; i < values.original.size(); ++i)
    values.original[i] = std::sin(float(i) * 0.71f) * 1.3f + 0.013f;
  if (!nvfp4) {
    for (size_t i = 0; i < values.original.size(); ++i) {
      const auto half = static_cast<std::float16_t>(values.original[i]);
      input.data<uint16_t>()[i] = std::bit_cast<uint16_t>(half);
      values.rounded[i] = float(half);
    }
    return values;
  }
  for (size_t base = 0; base < values.original.size(); base += 16) {
    float peak = 0;
    for (float v : std::span(values.original).subspan(base, 16)) peak = std::max(peak, std::abs(v));
    const float scale = peak / 127;
    input.data<float>()[64 + base / 16] = scale;
    for (size_t i = base; i < base + 16; ++i) {
      const auto q = int8_t(std::nearbyint(values.original[i] / scale));
      input.data<int8_t>()[i] = q;
      values.rounded[i] = float(q) * scale;
    }
  }
  return values;
}

void run(VkDeviceContext& ctx, const SafeTensorsFile& fixture, bool nvfp4) {
  const std::string name = nvfp4 ? "model.llm.layers.0.mlp.experts.w13_weight" :
                                   "model.llm.layers.20.mlp.experts.w13_weight";
  const auto view = test_value(NativeExpertView::create(fixture, name));
  const auto packed = test_value(fixture.find(name))->bytes;
  const auto scales = test_value(fixture.find(name + "_scale"))->bytes;
  float outer = 1.0f;
  if (nvfp4) {
    float amax, denominator;
    std::memcpy(&amax, test_value(fixture.find(name + "_amax"))->bytes.data(), sizeof(amax));
    std::memcpy(&denominator, test_value(fixture.find(name + "_outer_scale_denominator"))->bytes.data(), sizeof(denominator));
    outer = amax / denominator;
  }
  std::array<float, 2304> decoded{};
  test_ok(view.decode_row(0, 0, decoded));

  constexpr auto usage = VK_BUFFER_USAGE_STORAGE_BUFFER_BIT;
  auto a = test_value(Buffer::create(ctx, 512, usage));
  auto b = test_value(Buffer::create(ctx, 512, usage));
  auto c = test_value(Buffer::create(ctx, (rows * columns + 1) * sizeof(float), usage));
  const auto activations = prepare_input(a, nvfp4);
  const char* shader = nvfp4 ? "native_quant_nvfp4" : "native_quant_mxfp8";
  auto batch = test_value(KernelBatch::create(ctx, 1));
  test_ok(batch.add(shader, shader, {8,32,8,1,0,true,3}, {1,1,1}, {{0,a},{1,b},{2,c,true}}));
  test_ok(batch.prepare());
  double arithmetic = 0, approximation = 0;
  static_assert(decoded.size() % (columns * depth) == 0);
  // Eight distinct K32 windows form each test tile's columns. Cover both K16
  // scales of each NVFP4 window and every K32 scale in the captured MXFP8 row.
  for (size_t first = 0; first < decoded.size(); first += columns * depth) {
    for (size_t col = 0; col < columns; ++col) {
      const auto offset = first + col * depth;
      if (nvfp4) {
        std::memcpy(b.data<uint8_t>() + col * 16, packed.data() + offset / 2, 16);
        b.data<uint32_t>()[32 + col] = uint32_t(scales[offset / 16]) |
                                     (uint32_t(scales[offset / 16 + 1]) << 8);
        b.data<float>()[40 + col] = outer;
      } else {
        std::memcpy(b.data<uint8_t>() + col * depth, packed.data() + offset, depth);
        b.data<uint32_t>()[64 + col] = scales[offset / depth];
      }
    }
    auto* out = c.data<float>();
    std::fill_n(out, rows * columns, std::numeric_limits<float>::quiet_NaN());
    out[rows * columns] = -1234.5f;
    test_ok(batch.run());
    test_require(out[rows * columns] == -1234.5f, "native DPAS output guard");
    for (size_t row = 0; row < rows; ++row) {
      for (size_t col = 0; col < columns; ++col) {
        double rounded = 0, original = 0;
        for (size_t k = 0; k < depth; ++k) {
          const double w = decoded[first + col * depth + k];
          rounded += w * activations.rounded[row * depth + k];
          original += w * activations.original[row * depth + k];
        }
        const float actual = out[row * columns + col];
        test_require(std::isfinite(actual), "nonfinite or missing native DPAS result");
        arithmetic = std::max(arithmetic, std::abs(actual - rounded));
        approximation = std::max(approximation, std::abs(actual - original));
      }
    }
  }
  const auto& d = batch.measurements().front().diagnostics;
  test_require(d.available && d.register_spill_stats && d.subgroup_size == 8 &&
               d.registers && d.registers <= 64 && !d.spills && !d.fills, "native SIMD8 resource gate");
  test_require(arithmetic < 2e-6, "native DPAS arithmetic oracle");
  std::cout << shader << " SIMD=" << d.subgroup_size << " GRF=" << d.registers
            << " spills=" << d.spills << " fills=" << d.fills << " arithmetic_max_abs=" << arithmetic
            << " original_fp32_max_abs=" << approximation << '\n';
}
}
int main() {
  auto ctx = test_value(VkDeviceContext::create());
  auto fixture = test_value(SafeTensorsFile::open(ZERO_NATIVE_FIXTURE_DIR "expert-rows.safetensors"));
  run(ctx, fixture, true);
  run(ctx, fixture, false);
}

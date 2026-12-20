#include "qwen-vl/resize.hpp"
#include <algorithm>
#include <cmath>
#include <cstring>
#include <functional>
#include <limits>

namespace zero::vl {
namespace {
constexpr int kBits = 22;

double cubic(double x) {
  x = std::abs(x);
  if (x < 1) return ((1.5 * x - 2.5) * x * x) + 1;
  if (x < 2) return (((x - 5) * x + 8) * x - 4) * -0.5;
  return 0;
}

struct Coefficients { int32_t* bounds; int32_t* weights; uint32_t stride; };

uint32_t tap_stride(double support) { return uint32_t(std::ceil(support))*2 + 1; }

Result<Coefficients> coefficients(uint32_t source, uint32_t target, ResizeWorkspace& ws) {
  const double scale = double(source) / target;
  const double filter_scale = std::max(1.0, scale);
  const double support = 2 * filter_scale;
  const double inverse_scale = 1.0 / filter_scale;
  const auto stride = tap_stride(support);
  const uint64_t count = uint64_t(target) * stride;
  if (count > SIZE_MAX / sizeof(int32_t)) return failure("resize coefficient size overflow");
  auto status = ws.bounds.resize_uninitialized(size_t(target) * 2 * sizeof(int32_t));
  if (!status) return std::unexpected(status.error());
  status = ws.weights.resize_uninitialized(size_t(count) * sizeof(int32_t));
  if (!status) return std::unexpected(status.error());
  if (uintptr_t(ws.bounds.data()) % alignof(int32_t) || uintptr_t(ws.weights.data()) % alignof(int32_t))
    return failure("unaligned resize coefficient storage", ErrorCode::validation);
  auto* bounds = reinterpret_cast<int32_t*>(ws.bounds.data());
  auto* weights = reinterpret_cast<int32_t*>(ws.weights.data());
  for (uint32_t i = 0; i < target; ++i) {
    const double center = (i + 0.5) * scale;
    const int first = std::max(0, int(center - support + 0.5));
    const int last = std::min(int(source), int(center + support + 0.5));
    const int n = last - first;
    bounds[2 * i] = first;
    bounds[2 * i + 1] = n;
    double sum = 0;
    for (int j = 0; j < n; ++j) sum += cubic((j + first - center + 0.5) * inverse_scale);
    for (uint32_t j = 0; j < stride; ++j) {
      double w = j < uint32_t(n) ? cubic((int(j) + first - center + 0.5) * inverse_scale) : 0;
      if (sum != 0) w /= sum;
      weights[size_t(i) * stride + j] = int32_t(w * (1 << kBits) + (w < 0 ? -0.5 : 0.5));
    }
  }
  return Coefficients{bounds, weights, stride};
}

uint8_t pixel(int32_t sum) { return uint8_t(std::clamp(sum >> kBits, 0, 255)); }

bool overlaps(std::span<const uint8_t> pixels, const DecodeBuffer& buffer) {
  if (pixels.empty() || !buffer.capacity()) return false;
  const std::less<const uint8_t*> before;
  return before(pixels.data(), buffer.data() + buffer.capacity()) &&
         before(buffer.data(), pixels.data() + pixels.size());
}
}

Result<size_t> resize_plan_bytes(uint32_t source, uint32_t target) {
  if (!source || source > 32'000'000 || !target || target > 65536)
    return failure("invalid resize coefficient dimensions", ErrorCode::validation);
  const auto stride = tap_stride(2*std::max(1.0, double(source)/target));
  return size_t(target)*(2+stride)*sizeof(int32_t);
}

Result<ResizeCoefficients> resize_coefficients(uint32_t source, uint32_t target, ResizeWorkspace& ws) {
  ZERO_CHECK(resize_plan_bytes(source, target));
  ZERO_ASSIGN(c, coefficients(source, target, ws));
  return ResizeCoefficients{{c.bounds, size_t(target) * 2},
                            {c.weights, size_t(target) * c.stride}, c.stride};
}

Result<PixelView> resize_cpu(PixelView input, uint32_t width, uint32_t height, ResizeWorkspace& ws) {
  const uint32_t sw = input.header.width, sh = input.header.height;
  if (overlaps(input.pixels, ws.horizontal) || overlaps(input.pixels, ws.output) ||
      overlaps(input.pixels, ws.bounds) || overlaps(input.pixels, ws.weights))
    return failure("resize input aliases workspace", ErrorCode::validation);
  if (!sw || !sh || !width || !height || width > 65536 || height > 65536 ||
      uint64_t(sw) * sh > 32'000'000 || uint64_t(width) * height > 32'000'000 ||
      (input.channels != 3 && input.channels != 4) ||
      input.stride < uint64_t(sw) * input.channels ||
      (sh > 1 && input.stride > (SIZE_MAX - uint64_t(sw) * input.channels) / (sh - 1)) ||
      size_t(sh - 1) * input.stride + size_t(sw) * input.channels > input.pixels.size())
    return failure("invalid resize dimensions or pixel view", ErrorCode::validation);
  const uint64_t temp_size = uint64_t(width) * sh * 3, out_size = uint64_t(width) * height * 3;
  if (temp_size > SIZE_MAX || out_size > SIZE_MAX) return failure("resize image size overflow");
  auto status = ws.output.resize_uninitialized(size_t(out_size));
  if (!status) return std::unexpected(status.error());
  const bool horizontal = width != sw, vertical = height != sh;
  if (horizontal && vertical) {
    status = ws.horizontal.resize_uninitialized(size_t(temp_size));
    if (!status) return std::unexpected(status.error());
  }
  if (horizontal) {
    auto c = coefficients(sw, width, ws);
    if (!c) return std::unexpected(c.error());
    auto* destination = vertical ? ws.horizontal.data() : ws.output.data();
    for (uint32_t y = 0; y < sh; ++y) for (uint32_t x = 0; x < width; ++x) {
      int32_t sums[3]{1 << (kBits - 1), 1 << (kBits - 1), 1 << (kBits - 1)};
      const auto* p = input.pixels.data() + size_t(y) * input.stride + size_t(c->bounds[2*x]) * input.channels;
      const auto* k = c->weights + size_t(x) * c->stride;
      for (int j = 0; j < c->bounds[2*x+1]; ++j, p += input.channels)
        for (int channel = 0; channel < 3; ++channel) sums[channel] += p[channel] * k[j];
      for (size_t channel = 0; channel < 3; ++channel) destination[(size_t(y)*width+x)*3+channel] = pixel(sums[channel]);
    }
  }
  if (vertical) {
    auto c = coefficients(sh, height, ws);
    if (!c) return std::unexpected(c.error());
    const auto* source = horizontal ? ws.horizontal.data() : input.pixels.data();
    const size_t source_stride = horizontal ? size_t(width)*3 : input.stride;
    const uint32_t source_channels = horizontal ? 3 : input.channels;
    for (uint32_t y = 0; y < height; ++y) for (size_t x = 0; x < size_t(width)*3; ++x) {
      int32_t sum = 1 << (kBits - 1);
      const auto* k = c->weights + size_t(y) * c->stride;
      const size_t offset = source_channels == 3 ? x : (x/3)*source_channels+x%3;
      for (int j = 0; j < c->bounds[2*y+1]; ++j)
        sum += source[size_t(c->bounds[2*y]+j)*source_stride+offset] * k[j];
      ws.output.data()[size_t(y)*width*3+x] = pixel(sum);
    }
  } else if (!horizontal) {
    for (uint32_t y = 0; y < sh; ++y) {
      const auto* source = input.pixels.data()+size_t(y)*input.stride;
      auto* destination = ws.output.data()+size_t(y)*width*3;
      if (input.channels == 3) std::memcpy(destination,source,size_t(width)*3);
      else for (uint32_t x = 0; x < width; ++x) std::memcpy(destination+size_t(x)*3,source+size_t(x)*4,3);
    }
  }
  return PixelView{{input.header.format, width, height}, 3, size_t(width)*3,
                   {ws.output.data(), size_t(out_size)}};
}
}

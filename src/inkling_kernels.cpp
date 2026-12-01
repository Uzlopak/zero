#include "inkling_kernels.hpp"
#include "q8_codec.hpp"
#include <bit>
#include <cmath>
#include <cstring>

namespace zero {
uint32_t InklingKernels::groups(uint32_t n, uint32_t width) { return (n + width - 1) / width; }

Status InklingKernels::shape(bool valid, std::string_view name) {
  if (!valid) return failure("Invalid " + std::string(name) + " shape or format");
  return {};
}

std::span<const float> InklingKernels::view(const KernelValue& x) { return x.reference; }

Result<size_t> InklingKernels::row_bytes(MatrixWeights w) {
  switch (w.type) {
    case GgufType::F32: return size_t(w.k) * 4;
    case GgufType::F16: case GgufType::BF16: return size_t(w.k) * 2;
    case GgufType::Q8_0: return q8_row_bytes(w.k);
    default: return failure("Unsupported dense GGUF format", ErrorCode::unsupported);
  }
}

namespace {
float read_weight(std::span<const uint8_t> row, GgufType type, size_t i) {
  if (type == GgufType::F32) {
    float v;
    std::memcpy(&v, row.data() + i * 4, 4);
    return v;
  }
  uint16_t bits;
  std::memcpy(&bits, row.data() + i * 2, 2);
  if (type == GgufType::BF16) return std::bit_cast<float>(uint32_t(bits) << 16);
  const unsigned exp = (bits >> 10) & 31;
  const unsigned mantissa = bits & 1023;
  float v = exp ? std::ldexp(1.0f + float(mantissa) / 1024, int(exp) - 15)
                : std::ldexp(float(mantissa), -24);
  if (exp == 31) v = mantissa ? NAN : INFINITY;
  return (bits & 0x8000) ? -v : v;
}

}

Result<std::vector<float>> InklingKernels::project(uint32_t m, std::span<const float> x, MatrixWeights w) {
  ZERO_ASSIGN(stride, row_bytes(w));
  ZERO_CHECK(shape(w.k && w.n && m && x.size() == size_t(m) * w.k && w.raw.size() == stride * w.n,
        "dense projection"));
  std::vector<float> y(size_t(m) * w.n);
  for (uint32_t t = 0; t < m; ++t) {
    const auto input = x.subspan(size_t(t) * w.k, w.k);
    for (uint32_t n = 0; n < w.n; ++n) {
      const auto row = w.raw.subspan(size_t(n) * stride, stride);
      float result = 0.0f;
      if (w.type == GgufType::Q8_0) {
        ZERO_ASSIGN(dot, q8_dot_row(row, input));
        result = dot;
      } else {
        for (size_t k = 0; k < input.size(); ++k) result += input[k] * read_weight(row, w.type, k);
      }
      y[size_t(t) * w.n + n] = result;
    }
  }
  return y;
}

void InklingKernels::rms_inplace(std::span<float> row, float epsilon) {
  float sq = 0.0f;
  for (float v : row) sq += v * v;
  const float scale = 1.0f / std::sqrt(sq / float(row.size()) + epsilon);
  for (float& v : row) v *= scale;
}

Result<InklingKernels> InklingKernels::create(VkDeviceContext& ctx, float norm_epsilon) {
  if (!std::isfinite(norm_epsilon) || norm_epsilon <= 0)
    return failure("Invalid RMS norm epsilon");
  ZERO_ASSIGN(batch, KernelBatch::create(ctx));
  return InklingKernels(ctx, norm_epsilon, std::move(batch));
}

Result<KernelValue*> InklingKernels::input(std::span<const float> data) {
  ZERO_ASSIGN(buffer, kernel_upload(ctx_, data));
  values_.push_back({std::move(buffer), {data.begin(), data.end()}});
  return &values_.back();
}

Result<KernelValue*> InklingKernels::output(std::string name, std::vector<float> expected) {
  ZERO_ASSIGN(buffer, kernel_buffer(ctx_, expected.size() * sizeof(float)));
  values_.push_back({std::move(buffer), std::move(expected)});
  auto& item = values_.back();
  std::fill_n(item.buffer.data<float>(), item.reference.size(), NAN);
  check(std::move(name), item);
  return &item;
}

void InklingKernels::check(std::string name, const KernelValue& item) {
  checks_.push_back({std::move(name), &item, {}});
}

Result<std::unordered_map<std::string, float>> InklingKernels::verify() const {
  std::unordered_map<std::string, float> errors;
  for (const auto& [name, value, updated] : checks_) {
    const auto expected = updated.empty() ? view(*value) : std::span<const float>(updated);
    ZERO_ASSIGN(error, kernel_max_error({value->buffer.data<float>(), expected.size()}, expected));
    ZERO_CHECK(require_kernel_accuracy(name, error));
    auto& maximum = errors[name];
    maximum = std::max(maximum, error);
  }
  return errors;
}

Result<Buffer*> InklingKernels::params(float threshold, float position_scale, float cap) {
  const std::array floats{epsilon_, threshold, position_scale, cap};
  return upload<float>(floats);
}

Result<InklingKernels::Weights> InklingKernels::upload(MatrixWeights w) {
  ZERO_ASSIGN(stride, row_bytes(w));
  ZERO_CHECK(shape(w.k && w.n && w.raw.size() == stride * w.n, "matrix"));
  if (w.type == GgufType::Q8_0) {
    ZERO_ASSIGN(packed, pack_q8_rows(w.raw));
    ZERO_ASSIGN(payload, upload<uint32_t>(packed.payload));
    ZERO_ASSIGN(scales, upload<uint32_t>(packed.scales));
    return Weights{*payload, *scales};
  }
  ZERO_ASSIGN(buffer, kernel_buffer(ctx_, (w.raw.size() + 3) & ~size_t(3)));
  std::memcpy(buffer.mapped(), w.raw.data(), w.raw.size());
  std::memset(buffer.data<uint8_t>() + w.raw.size(), 0, buffer.size() - w.raw.size());
  auxiliary_.push_back(std::move(buffer));
  return Weights{auxiliary_.back(), auxiliary_.back()};
}

}

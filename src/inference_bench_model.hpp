#pragma once
#include "inference_bench.hpp"
#include "model_runner.hpp"

namespace zero {
class InferenceBenchModel final : public InferenceBenchBackend {
 public:
  explicit InferenceBenchModel(ModelRunner& runner):runner_(runner) {}
  [[nodiscard]] Status reset() override;
  [[nodiscard]] Status prefill(std::span<const uint32_t>,bool logits) override;
  [[nodiscard]] Status forward(uint32_t) override;
  [[nodiscard]] Status synchronize() override;
  uint32_t position() const override;
 private:
  ModelRunner& runner_;
};
}

#pragma once
// Runners that wait for every submission, as a benchmark sequence.
#include "bench/bench.hpp"

namespace zero {
template <class Model>
class InferenceBenchRunnerBackend final : public InferenceBenchBackend {
 public:
  explicit InferenceBenchRunnerBackend(Model& model):model_(model) {}
  // A failed Level Zero clear faults the runner, which the next step reports.
  [[nodiscard]] Status reset() override { model_.reset(); return {}; }
  [[nodiscard]] Status prefill(std::span<const uint32_t> ids,bool) override {
    ZERO_CHECK(model_.prefill(ids));
    // The GPU already selects a token; reject invalid logits before publishing timings.
    ZERO_CHECK(model_.selected());
    return {};
  }
  [[nodiscard]] Status forward(uint32_t id) override {
    ZERO_CHECK(model_.forward(id));
    ZERO_CHECK(model_.selected());
    return {};
  }
  [[nodiscard]] Status synchronize() override { return {}; }
  uint32_t position() const override { return uint32_t(model_.position()); }
 private:
  Model& model_;
};
}

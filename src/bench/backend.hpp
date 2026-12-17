#pragma once
// Runners that wait for every submission, as a benchmark sequence.
#include "bench/bench.hpp"

namespace zero {
template <class Model>
class InferenceBenchRunnerBackend final : public InferenceBenchBackend {
 public:
  explicit InferenceBenchRunnerBackend(Model& model,const InferenceBenchOptions& o={}):
      model_(model),temperature_(o.temperature),top_p_(o.top_p),seed_(o.seed),penalties_(o.penalties) {}
  // A failed Level Zero clear faults the runner, which the next step reports.
  [[nodiscard]] Status reset() override {
    model_.reset();
    // Reset draw state outside timing so warmup and every repetition replay the same sampler workload.
    if constexpr(requires {model_.set_sampling(temperature_,top_p_,seed_,penalties_);})
      return model_.set_sampling(temperature_,top_p_,seed_,penalties_);
    if(temperature_>0 || penalties_.enabled())return failure("runner does not support sampling",ErrorCode::unsupported);
    return {};
  }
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
  ExpertReads expert_reads() const override {
    if constexpr(requires {model_.expert_reads();}) return model_.expert_reads();
    return {};
  }
  uint32_t position() const override { return uint32_t(model_.position()); }
 private:
  Model& model_;
  double temperature_,top_p_;
  uint64_t seed_;
  PenaltyParams penalties_;
};
}

#pragma once
#include "core/filters.hpp"
#include "core/grammar.hpp"
#include "runner/kernel.hpp"
#include "runner/advanced.hpp"
#include "ze/batch.hpp"

#include <map>
#include <memory>
#include <span>

namespace zero {
class Qwen4ZeGrammar {
 public:
  [[nodiscard]] static Result<std::unique_ptr<Qwen4ZeGrammar>> create(ZeContext&, const std::string& directory,
      std::span<const GrammarToken> vocabulary);
  [[nodiscard]] Status configure(const ByteGrammar*);
  [[nodiscard]] Status force(std::optional<uint32_t>);
  bool counted() const { return counted_; }
  [[nodiscard]] Status set_filters(const SamplingFilters&);
  std::span<const TokenProbability> probabilities(uint32_t row) const;
  bool enabled() const { return enabled_ || filters_; }
  [[nodiscard]] Status advanced_history(std::span<const uint32_t> tokens,uint32_t rows) {
    return use_advanced_ ? advanced_->update(tokens,rows) : Status{};
  }
  static constexpr uint32_t variants=19;
  uint32_t variant() const {
    // Each specialized graph has four mask variants, with stable bindings
    // across changes of thresholds, seed and history.
    if (use_advanced_ && (advanced_->compact() || advanced_->dense_typical())) {
      const auto base=advanced_->compact()?11u:15u;
      return base+(!enabled_?0u:stack_?3u:1u+uint32_t(counted_));
    }
    if (!enabled_) return use_advanced_?7u:4u;
    if (stack_) return use_advanced_?10u:filters_?9u:8u;
    return (use_advanced_?5u:filters_?2u:0u)+uint32_t(counted_);
  }
  struct Buffers {
    const ZeBuffer &logits, &partials, &picks, &sample_partials, &params, &sampled, &ids;
  };
  // State and masks remain device-only. The sampling gate is host-controlled, as in the normal selector.
  [[nodiscard]] Status record(ZeBatch&, const Buffers&, uint32_t rows, ZeGate& sampling);
  const ZeBuffer& state_buffer() const { return state_; }  // test readback, not used by generation
 private:
  explicit Qwen4ZeGrammar(ZeContext& context) : context_(context) {}
  ZeContext& context_;
  std::map<std::string, Qwen4ZeKernel> kernels_;
  ZeBuffer control_, state_, row_states_, metadata_, bytes_, program_;
  std::optional<ZeBuffer> single_;
  ZeBuffer settings_,bias_,reports_,workspace_;
  [[nodiscard]] Status reset_program(const ByteGrammar&);
  std::unique_ptr<Qwen4Advanced> advanced_;
  bool use_advanced_=false,filters_=false,stack_=false;
  uint32_t probability_count_=0;
  bool forced_=false, resume_=false;
  uint32_t vocab_ = 0;
  std::weak_ptr<const ByteGrammar> uploaded_;
  std::string directory_;
  bool enabled_ = false, counted_ = false;
};
}

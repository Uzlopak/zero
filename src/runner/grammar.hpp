#pragma once
#include "core/grammar.hpp"
#include "runner/kernel.hpp"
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
  bool counted() const { return counted_; }
  bool enabled() const { return enabled_; }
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
  uint32_t vocab_ = 0;
  std::weak_ptr<const ByteGrammar> uploaded_;
  std::string directory_;
  bool enabled_ = false, counted_ = false;
};
}

#pragma once
#include "serve/generate.hpp"
#include "core/dispatch_trace.hpp"
#include <memory>

namespace zero::serve {
// Diagnostic-only: calls must already be serialized by SequenceScheduler.
// Kernel durations include overlapping dispatches; they are not GPU busy time.
class ModelTrace {
 public:
  enum class Phase {prefill,decode,mixed};
  std::string graph(Phase) const;
  std::string schedule() const;
  [[nodiscard]] Status save(const std::string& directory) const;
 private:
  friend class TracedModel;
  struct Step {Phase phase;std::string context;double start_ms,wall_ms,kernel_ms;size_t inputs,selected;bool ok;};
  DispatchTrace prefill_,decode_,mixed_;
  const std::chrono::steady_clock::time_point epoch_=std::chrono::steady_clock::now();
  std::vector<Step> steps_;
  DispatchTrace& recorder(Phase p) {return p==Phase::prefill?prefill_:p==Phase::decode?decode_:mixed_;}
  const DispatchTrace& recorder(Phase p) const {return p==Phase::prefill?prefill_:p==Phase::decode?decode_:mixed_;}
};
[[nodiscard]] Result<std::unique_ptr<ServeModel>> trace_model(std::unique_ptr<ServeModel>,ModelTrace&,uint32_t slot);
}

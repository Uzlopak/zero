#pragma once
// granit's draft-length rule (qwen4_draft_rule.hpp) on the GPU, after each draft of an MTP chain: mtp_gate takes
// the draft's probability from its head's logits and, once a draft goes, clears the launch arguments of the next
// draft's dispatches (a ZeGate), so the rest of the chain launches no work. The host writes the threshold before a
// chain and reads how many drafts stayed, with their probabilities, after it.
#include "qwen4/speculation/qwen4_draft_rule.hpp"
#include "qwen4/ze/qwen4_ze_kernel.hpp"
#include "ze/ze_batch.hpp"

namespace zero {
class Qwen4ZeDraftGate {
 public:
  static constexpr uint32_t max_drafts=4;   // Qwen4DraftGate::probability
  // `rows`: the vocabulary the draft head scores.
  [[nodiscard]] static Result<Qwen4ZeDraftGate> create(ZeContext&, const std::string& kernel_directory, uint32_t rows);
  // After draft `draft` (from 0) of a chain: its probability from `exact`, its logits (-inf where not scored), and
  // `screen`, the scores of those -inf rows (the logits again without a screen); its choice is word 0 of `token` (-1
  // for none). The sums run behind the batch's gate, the draft's own (set with written_on_gpu: the decision before
  // writes it), and the decision always; it opens or clears `next`, the next draft's gate (nullptr after the chain's
  // last draft). Leaves the batch without a gate.
  [[nodiscard]] Status record(ZeBatch&, uint32_t draft, const ZeBuffer& screen, const ZeBuffer& exact,
                              const ZeBuffer& token, const ZeGate* next) const;
  Qwen4DraftGate& state() const { return *state_.data<Qwen4DraftGate>(); }

 private:
  explicit Qwen4ZeDraftGate(Qwen4ZeKernel kernel) : kernel_(std::move(kernel)) {}
  Qwen4ZeKernel kernel_;
  uint32_t rows_=0;
  ZeBuffer partials_, state_;
  ZeGate spare_;   // the last draft's decision writes here; nothing reads it
};
}

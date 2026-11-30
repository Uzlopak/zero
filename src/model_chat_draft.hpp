#pragma once
#include "model_chat.hpp"
#include "model_ngram.hpp"

#include <cstddef>
#include <cstdint>
#include <optional>

namespace zero {
// Speculative chat steps: the speculator or history n-grams propose up to
// `drafts` tokens, and the runner's verifier selects every token on the GPU.
class ChatDrafting {
 public:
  enum class Source { ngram, mtp };
  ChatDrafting(ModelRunner& runner, size_t vocab, Source source, uint32_t drafts);
  // Adds the drafting step and history hooks. The object must outlive them.
  [[nodiscard]] ChatControls attach(ChatControls controls);
  void start_reply() { rounds_ = accepted_ = 0; }
  // Accepted drafts per verified round of this reply; empty without rounds.
  std::optional<double> accepted_per_round() const;
  const char* name() const { return source_ == Source::mtp ? "mtp" : "ngram"; }

 private:
  [[nodiscard]] Result<std::vector<int32_t>> advance(uint32_t token, uint32_t limit);
  ModelRunner& runner_;
  const size_t vocab_;
  const Source source_;
  const uint32_t drafts_;
  NgramDraft history_;
  size_t rounds_ = 0, accepted_ = 0;
};

bool run_model_chat_draft_tests();
}

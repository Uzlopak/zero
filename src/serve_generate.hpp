#pragma once
#include "serve_request.hpp"
#include "status.hpp"

#include <functional>
#include <span>
#include <vector>

namespace zero::serve {
// One sequence of a loaded model. Tokens are selected by the model itself, on
// the device for real backends.
class ServeModel {
 public:
  virtual ~ServeModel() = default;
  // Sampling for the selections that follow; temperature 0 is greedy.
  [[nodiscard]] virtual Status configure(const SamplingParams&) = 0;
  // Consumes prompt tokens that need no selection.
  [[nodiscard]] virtual Status feed(std::span<const uint32_t>) = 0;
  // Consumes the tokens and returns the one selected after the last.
  [[nodiscard]] virtual Result<int32_t> select(std::span<const uint32_t>) = 0;
  // Keeps the first `position` tokens; 0 starts over. May refuse other values.
  [[nodiscard]] virtual Status rewind(uint32_t position) = 0;
  // Prompt tokens fed between checks that the reply is still wanted.
  virtual size_t prefill_chunk() const { return 256; }
  // Drafting: the most tokens one step can feed beyond its first (0: none).
  virtual uint32_t draft_width() const { return 0; }
  // Feeds `pending` and returns the following tokens, selected as configured; every input it
  // consumed is `pending` and all but the last returned token.
  [[nodiscard]] virtual Result<std::vector<uint32_t>> draft(uint32_t pending);
};

enum class Finish { stop, length };
struct Generation {
  uint32_t prompt_tokens = 0, cached_tokens = 0, completion_tokens = 0;
  Finish finish = Finish::stop;
  bool interrupted = false;  // abandoned while the prompt was being processed
};
// Returns false to end the reply early.
using TokenSink = std::function<Result<bool>(int32_t)>;

// Runs requests on one model, keeping the longest prefix it can reuse.
class Session {
 public:
  Session(ServeModel& model, uint32_t context, std::function<bool(int32_t)> is_stop)
      : model_(model), context_(context), is_stop_(std::move(is_stop)) {}
  // `wanted`, when given, is asked before each prompt chunk.
  [[nodiscard]] Result<Generation> run(std::span<const uint32_t> prompt, const SamplingParams&, const TokenSink&,
                                       const std::function<bool()>& wanted = {});
  uint32_t context() const { return context_; }
 private:
  [[nodiscard]] Result<Generation> generate(std::span<const uint32_t>, const SamplingParams&, const TokenSink&,
                                            const std::function<bool()>& wanted);
  ServeModel& model_;
  const uint32_t context_;
  std::function<bool(int32_t)> is_stop_;
  std::vector<uint32_t> consumed_;  // the tokens the model's state holds
  bool dirty_ = false;
};
}

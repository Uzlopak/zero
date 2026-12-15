#pragma once
// Serves a Qwen4 runner: both take sampling, prefill, a selected token and speculate() alike.
#include "serve/generate.hpp"

#include <memory>
#include <optional>

namespace zero { class Tokenizer; }
namespace zero::serve {
template <class Runner>
class RunnerModel : public ServeModel {
 public:
  // `keep` holds what the runner borrows (the mapped GGUF, the tokenizer, the engram).
  RunnerModel(std::shared_ptr<void> keep, std::unique_ptr<Runner> runner, uint32_t draft, const Tokenizer* tokenizer = nullptr)
      : keep_(std::move(keep)), runner_(std::move(runner)), draft_(draft), tokenizer_(tokenizer) {}
  Status constrain(const ByteGrammar* program) override {
    if constexpr (requires { runner_->set_grammar(program, tokenizer_); }) return runner_->set_grammar(program, tokenizer_);
    else return ServeModel::constrain(program);
  }
  Status configure(const SamplingParams& params) override {
    const bool greedy = params.temperature < greedy_temperature;
    ZERO_CHECK(runner_->set_sampling(greedy ? 0.0 : params.temperature, params.top_p, params.seed));
    pending_sampling_ = params;
    pending_sampling_->temperature = greedy ? 0.0 : params.temperature;
    return {};
  }
  Status feed(std::span<const uint32_t> tokens, size_t following) override {
    if constexpr (requires { runner_->prefill(tokens, following); }) ZERO_CHECK(runner_->prefill(tokens, following));
    else ZERO_CHECK(runner_->prefill(tokens));
    position_ += uint32_t(tokens.size());
    return {};
  }
  Result<int32_t> select(std::span<const uint32_t> tokens) override {
    Selection scope(*runner_);
    ZERO_CHECK(begin_selection());
    ZERO_CHECK(feed(tokens, 0));
    return runner_->selected();
  }
  // The recurrent state cannot step back: only keeping everything or nothing works.
  Status rewind(uint32_t position) override {
    if (!position) runner_->reset();
    else if (position != position_) return failure("this model cannot rewind");
    position_ = position;
    return {};
  }
  // A runner that reads wider prompt pieces than the default names its widest.
  size_t prefill_chunk() const override {
    if constexpr (requires { Runner::prefill_piece; }) return Runner::prefill_piece;
    else return ServeModel::prefill_chunk();
  }
  uint32_t draft_width() const override { return draft_; }
  Result<size_t> load_state(const std::string& path, std::span<const uint32_t> input) override {
    if constexpr (requires { runner_->load_state(path, input); }) {
      ZERO_ASSIGN(restored, runner_->load_state(path, input));
      if (restored) position_ = uint32_t(restored);
      return restored;
    } else {
      return size_t(0);
    }
  }
  Status checkpoint(bool end) override {
    if constexpr (requires { runner_->checkpoint(end); }) return runner_->checkpoint(end);
    else return {};
  }
  Result<size_t> restore_checkpoint(std::span<const uint32_t> input, size_t beyond) override {
    if constexpr (requires { runner_->restore_checkpoint(input, beyond); }) {
      ZERO_ASSIGN(restored, runner_->restore_checkpoint(input, beyond));
      if (restored) position_ = uint32_t(restored);
      return restored;
    } else {
      return size_t(0);
    }
  }
  CheckpointUse checkpoint_use() const override {
    if constexpr (requires { runner_->checkpoint_count(); runner_->checkpoint_bytes(); })
      return {runner_->checkpoint_count(), runner_->checkpoint_bytes()};
    else return {};
  }
  Status save_state(const std::string& path) override {
    if constexpr (requires { runner_->save_state(path); }) return runner_->save_state(path);
    else return {};
  }
  Speculation speculation() const override {
    Speculation counts;
    if constexpr (requires { runner_->drafted(); runner_->accepted(); }) {
      counts.proposed = runner_->drafted();
      counts.accepted = runner_->accepted();
    }
    if constexpr (requires { runner_->drafted_at(); runner_->accepted_at(); }) {
      const auto offered = runner_->drafted_at(), accepted = runner_->accepted_at();
      for (size_t i = 0; i < Speculation::positions && i < offered.size(); ++i) {
        counts.proposed_at[i] = offered[i];
        counts.accepted_at[i] = accepted[i];
      }
    }
    return counts;
  }
  Result<std::vector<uint32_t>> draft(uint32_t pending) override {
    Selection scope(*runner_);
    ZERO_CHECK(begin_selection());
    ZERO_ASSIGN(selected, runner_->speculate(pending));
    position_ += uint32_t(selected.size());
    return selected;
  }

 private:
  [[nodiscard]] Status begin_selection() {
    if (!pending_sampling_) return {};
    // Prompt-only prefill samples too: restart once so cache reuse and chunking cannot shift output draws.
    ZERO_CHECK(runner_->set_sampling(pending_sampling_->temperature, pending_sampling_->top_p, pending_sampling_->seed));
    pending_sampling_.reset();
    return {};
  }
  struct Selection {
    Runner& runner;
    explicit Selection(Runner& value) : runner(value) {
      if constexpr (requires { runner.constraint_selection(true); }) runner.constraint_selection(true);
    }
    ~Selection() {
      if constexpr (requires { runner.constraint_selection(false); }) runner.constraint_selection(false);
    }
  };
  std::shared_ptr<void> keep_;
  std::unique_ptr<Runner> runner_;
  const uint32_t draft_;
  const Tokenizer* tokenizer_;
  uint32_t position_ = 0;
  std::optional<SamplingParams> pending_sampling_;
};
}

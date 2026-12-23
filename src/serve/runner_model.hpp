#pragma once
// Serves a Qwen4 runner: both take sampling, prefill, a selected token and speculate() alike.
#include "serve/generate.hpp"

#include <memory>
#include <optional>

namespace zero { class Tokenizer; struct CacheInspection; }
namespace zero::serve {
template <class Runner>
class RunnerModel : public ServeModel {
 public:
  // `keep` holds what the runner borrows (the mapped GGUF, the tokenizer, the engram).
  RunnerModel(std::shared_ptr<void> keep, std::unique_ptr<Runner> runner, uint32_t draft, const Tokenizer* tokenizer = nullptr)
      : keep_(std::move(keep)), runner_(std::move(runner)), draft_(draft), tokenizer_(tokenizer) {}
  [[nodiscard]] Status set_vision(const VisionPrompt& input) override {
    if constexpr (requires { runner_->set_vision(input); }) return runner_->set_vision(input);
    else return ServeModel::set_vision(input);
  }
  [[nodiscard]] Result<bool> keep_vision() override {
    if constexpr (requires { runner_->keep_vision(); }) return runner_->keep_vision();
    else return false;
  }
  [[nodiscard]] Status restore_vision(size_t end) override {
    if constexpr (requires { runner_->restore_vision(end); }) {
      ZERO_CHECK(runner_->restore_vision(end));
      position_=uint32_t(end);
      return {};
    } else return ServeModel::restore_vision(end);
  }
  Status force_token(std::optional<uint32_t> id) override {
    if constexpr (requires { runner_->force_token(id,tokenizer_); }) return runner_->force_token(id,tokenizer_);
    else return ServeModel::force_token(id);
  }
  Status constrain(const ByteGrammar* program) override {
    if constexpr (requires { runner_->set_grammar(program, tokenizer_); }) return runner_->set_grammar(program, tokenizer_);
    else return ServeModel::constrain(program);
  }
  std::span<const TokenProbability> probabilities(uint32_t row) const override {
    if constexpr (requires { runner_->probabilities(row); }) return runner_->probabilities(row);
    else return {};
  }
  Status configure(const SamplingParams& params) override {
    if constexpr (requires { runner_->set_filters(params.filters,tokenizer_); }) {
      if (params.filters.advanced.enabled()) {
        auto filters=params.filters;
        filters.advanced.seed=params.seed;
        ZERO_CHECK(runner_->set_filters(filters,tokenizer_));
      } else ZERO_CHECK(runner_->set_filters(params.filters,tokenizer_));
    }
    const bool greedy = params.temperature < greedy_temperature;
    ZERO_CHECK(runner_->set_sampling(greedy ? 0.0 : params.temperature, params.top_p, params.seed, params.penalties));
    pending_sampling_ = params;
    pending_sampling_->temperature = greedy ? 0.0 : params.temperature;
    return {};
  }
  Status feed(std::span<const uint32_t> tokens, size_t following) override {
    if constexpr (requires { runner_->prefill_only(tokens, following); }) {
      if (following) ZERO_CHECK(runner_->prefill_only(tokens, following));
      else ZERO_CHECK(runner_->prefill(tokens, following));
    } else if constexpr (requires { runner_->prefill(tokens, following); }) ZERO_CHECK(runner_->prefill(tokens, following));
    else ZERO_CHECK(runner_->prefill(tokens));
    position_ += uint32_t(tokens.size());
    return {};
  }
  [[nodiscard]] Result<bool> feed_pair(ServeModel& peer,std::span<const uint32_t> a,
                                       std::span<const uint32_t> b) override {
    if constexpr (requires { runner_->prefill_pair(*runner_,a,b); }) {
      auto* other=dynamic_cast<RunnerModel*>(&peer);
      if (!other) return false;
      ZERO_ASSIGN(done,runner_->prefill_pair(*other->runner_,a,b));
      if (done) {
        position_+=uint32_t(a.size());
        other->position_+=uint32_t(b.size());
      }
      return done;
    }
    return false;
  }
  [[nodiscard]] Result<bool> feed_layers(std::span<const uint32_t> p,size_t following,
                                         const std::function<void()>& yield) override {
    if constexpr (requires { runner_->prefill_layers(p,following,yield); }) {
      ZERO_ASSIGN(done,runner_->prefill_layers(p,following,yield));
      if (done) position_+=uint32_t(p.size());
      return done;
    }
    return false;
  }
  [[nodiscard]] Result<size_t> feed_piece(std::span<const uint32_t> p,size_t following,
                                          size_t limit=SIZE_MAX) override {
    if constexpr (requires { runner_->prefill_slice(p.size(),limit); })
      if (limit<p.size()) limit=runner_->prefill_slice(p.size(),limit);
    return ServeModel::feed_piece(p,following,limit);
  }
  Result<int32_t> select(std::span<const uint32_t> tokens) override {
    // The first selection still evaluates a prompt row, even for a one-token tail.
    const bool decode=!pending_sampling_;
    Selection scope(*runner_);
    ZERO_CHECK(begin_selection());
    if constexpr (requires { runner_->forward(uint32_t{}); }) {
      if (decode && tokens.size()==1) {
        ZERO_CHECK(runner_->forward(tokens.front()));
        ++position_;
        return runner_->selected();
      }
    }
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
  size_t prefill_piece(size_t count) const override {
    if constexpr (requires { runner_->prompt_piece(count); }) return runner_->prompt_piece(count);
    else return ServeModel::prefill_piece(count);
  }
  uint32_t draft_width() const override { return draft_; }
  const void* prefill_group() const override {
    if constexpr(requires {runner_->prefill_group();}) return runner_->prefill_group();
    return nullptr;
  }
  const void* batch_group() const override {
    if constexpr(requires { runner_->sequence_group(); })return runner_->sequence_group();
    else return nullptr;
  }
  void enable_profile(bool on) override {
    if constexpr(requires {runner_->enable_profile(on);})runner_->enable_profile(on);
  }
  [[nodiscard]] Result<DecodeBatch> batch(std::span<const ModelStep> steps) override {
    if constexpr(requires { typename Runner::BatchStep; }) {
      std::vector<RunnerModel*> peers;
      struct Cleanup {
        std::vector<RunnerModel*>& peers;
        ~Cleanup(){for(auto* p:peers)if constexpr(requires {p->runner_->constraint_selection(false);})p->runner_->constraint_selection(false);}
      } cleanup{peers};
      std::vector<typename Runner::BatchStep> inputs;
      for(const auto& step:steps) {
        auto* peer=dynamic_cast<RunnerModel*>(step.model);
        if(!peer||peer->batch_group()!=batch_group())return failure("incompatible joint model");
        const bool prompt=peer->pending_sampling_.has_value() && !step.drafts;
        ZERO_CHECK(peer->begin_selection());
        if constexpr(requires {peer->runner_->constraint_selection(true);})peer->runner_->constraint_selection(true);
        peers.push_back(peer);
        inputs.push_back({peer->runner_.get(),step.token,step.drafts?std::min(step.maximum,peer->draft_):0u,prompt});
      }
      ZERO_ASSIGN(known,Runner::speculate_batch(inputs));
      if(known.tokens.size()!=peers.size())return failure("invalid joint result count",ErrorCode::internal);
      for(size_t i=0;i<peers.size();++i)peers[i]->position_+=uint32_t(known.tokens[i].size());
      return known;
    }else return ServeModel::batch(steps);
  }
  Result<size_t> load_state(const std::string& path, std::span<const uint32_t> input) override {
    if constexpr (requires { runner_->load_state(path, input); }) {
      ZERO_ASSIGN(restored, runner_->load_state(path, input));
      if (restored) position_ = uint32_t(restored);
      return restored;
    } else {
      return size_t(0);
    }
  }
  Status write_through() override {
    if constexpr (requires { runner_->write_through(); }) return runner_->write_through();
    else return {};
  }
  Status checkpoint(bool end) override {
    if constexpr (requires { runner_->checkpoint(end); }) return runner_->checkpoint(end);
    else return {};
  }
  [[nodiscard]] Status checkpoint_at(bool end,CheckpointRetention policy) override {
    if constexpr (requires { runner_->checkpoint(end,policy); }) return runner_->checkpoint(end,policy);
    else return checkpoint(end);
  }
  [[nodiscard]] Result<std::optional<GrowthTrace>> predict_growth(std::span<const uint32_t> p) const override {
    if constexpr (requires { runner_->predict_growth(p,draft_); }) return runner_->predict_growth(p,draft_);
    return std::nullopt;
  }
  void bind_growth(GrowthGuard* guard) override {
    if constexpr (requires { runner_->bind_growth(guard); }) runner_->bind_growth(guard);
  }
  bool reclaim_growth() override {
    if constexpr (requires { runner_->reclaim_growth(); }) return runner_->reclaim_growth();
    return false;
  }
  [[nodiscard]] Result<size_t> trim_idle() override {
    if constexpr (requires { runner_->trim_idle(); }) return runner_->trim_idle();
    return 0;
  }
  void observe_growth(GrowthTrace* trace) override {
    if constexpr (requires { runner_->observe_growth(trace); }) runner_->observe_growth(trace);
  }
  size_t shared_checkpoint(SharedCheckpointProbe& view) const override {
    if constexpr (requires { runner_->shared_checkpoint(view); }) return runner_->shared_checkpoint(view);
    return 0;
  }
  std::optional<size_t> local_checkpoint(std::span<const uint32_t> input) const override {
    if constexpr (requires { runner_->local_checkpoint(input); }) return runner_->local_checkpoint(input);
    return {};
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
  Result<size_t> restore_routed(std::span<const uint32_t> input,size_t beyond,const RestoreSelector& choose) override {
    if constexpr (requires { runner_->restore_checkpoint(input,beyond,choose); }) {
      ZERO_ASSIGN(restored,runner_->restore_checkpoint(input,beyond,choose));
      if(restored) position_=uint32_t(restored);
      return restored;
    } else return restore_checkpoint(input,beyond);
  }
  CheckpointUse checkpoint_use() const override {
    if constexpr (requires { runner_->pooled_checkpoint_bytes(); })
      return {runner_->checkpoint_count(),runner_->checkpoint_bytes(),runner_->pooled_checkpoint_bytes()};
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
    if constexpr (requires { runner_->mtp_threshold(); }) counts.mtp_threshold = runner_->mtp_threshold();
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
  Result<std::vector<uint32_t>> draft(uint32_t pending) override { return draft(pending,UINT32_MAX); }
  [[nodiscard]] Result<std::vector<uint32_t>> draft(uint32_t pending,uint32_t maximum) override {
    const uint32_t cap=std::min(maximum,draft_);
    if constexpr (!requires { runner_->speculate(pending,cap); }) {
      if (!cap) {
        ZERO_ASSIGN(token,select({&pending,1}));return std::vector<uint32_t>{uint32_t(token)};
      }
      if (cap<draft_)return failure("this runner does not support a per-step draft limit",ErrorCode::unsupported);
    }
    Selection scope(*runner_);
    ZERO_CHECK(begin_selection());
    const auto run=[&]() {
      if constexpr (requires { runner_->speculate(pending,cap); }) {
        if(maximum==UINT32_MAX)return runner_->speculate(pending);
        return runner_->speculate(pending,cap);
      }
      else return runner_->speculate(pending);
    };
    ZERO_ASSIGN(selected,run());
    position_ += uint32_t(selected.size());
    return selected;
  }

 private:
  friend struct zero::CacheInspection;
  [[nodiscard]] Status begin_selection() {
    if (!pending_sampling_) return {};
    // Some runners sample during prompt-only prefill: restart once so cache reuse and chunking cannot shift output draws.
    const auto& p = *pending_sampling_;
    ZERO_CHECK(runner_->set_sampling(p.temperature, p.top_p, p.seed, p.penalties));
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

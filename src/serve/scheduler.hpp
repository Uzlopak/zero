#pragma once
#include "serve/generate.hpp"
#include "serve/resume_cost.hpp"
#include "serve/draft_budget.hpp"
#include <condition_variable>
#include <mutex>
#include <deque>
#include <optional>
#include <atomic>

namespace zero::serve {
// Completed model calls are the normal scheduling boundary. During a
// suspended prefill only sibling decode steps can use the GPU.
class SequenceScheduler {
 public:
  enum class Work { decode, prefill, step };
  explicit SequenceScheduler(uint32_t draft_rows=0,size_t contended_prefill=0)
      :draft_rows_(draft_rows),contended_prefill_(contended_prefill) {}
  struct FeedTask {
    ServeModel* model;
    std::span<const uint32_t> tokens;
    std::optional<Result<size_t>> result;
  };
  class Turn {
   public:
    Turn(SequenceScheduler&,Work,FeedTask* feed=nullptr);
    ~Turn();
    Turn(const Turn&)=delete;
    Turn& operator=(const Turn&)=delete;
    uint32_t draft_limit(uint32_t configured) const { return std::min(configured,limit_); }
    size_t prefill_limit() const { return prefill_limit_; }
    void serve_steps(const void* group);
    bool limits_drafts() const { return limit_!=UINT32_MAX; }
   private:
    SequenceScheduler& scheduler_;
    uint64_t ticket_;
    bool owns_=true;
    uint32_t limit_=UINT32_MAX;
    size_t prefill_limit_=SIZE_MAX;
  };
  [[nodiscard]] Turn turn(Work work=Work::decode) { return Turn(*this,work); }
  [[nodiscard]] Result<std::vector<uint32_t>> execute(ModelStep);
  void inactive(ServeModel*);
  class PromptScope {
   public:
    explicit PromptScope(SequenceScheduler* s):scheduler_(s) { if (s) ++s->prompts_; }
    ~PromptScope() { if (scheduler_) --scheduler_->prompts_; }
    PromptScope(const PromptScope&)=delete;
    PromptScope& operator=(const PromptScope&)=delete;
   private:
    SequenceScheduler* scheduler_;
  };
  struct JointStats {uint64_t batches=0,sequences=0,prefill_batches=0,prefill_rows=0;};
  [[nodiscard]] JointStats joint_stats();
 private:
  friend struct SequenceSchedulerTest;
  struct StepTask {ModelStep request;std::optional<Result<std::vector<uint32_t>>> result;};
  struct Pending { uint64_t ticket;Work work;StepTask* step=nullptr;FeedTask* feed=nullptr; };
  void pair_feed(std::unique_lock<std::mutex>&,FeedTask&);
  std::atomic<size_t> prompts_=0;
  void run_steps(std::unique_lock<std::mutex>&,ServeModel& leader);
  uint64_t pick() const;
  std::mutex mutex_;
  std::condition_variable ready_;
  std::deque<Pending> pending_;
  uint64_t next_=0;
  unsigned burst_=0,burst_limit_=8;
  bool busy_=false;
  uint32_t draft_rows_=0;
  const size_t contended_prefill_;
  uint64_t draft_turn_=0;
  std::vector<ServeModel*> active_;
  JointStats joint_;
};

class ScheduledModel final:public ServeModel {
 public:
  ScheduledModel(ServeModel& model,SequenceScheduler& scheduler,std::optional<ResumeTiming> timing={})
      :model_(model),scheduler_(scheduler),timing_(timing) {}
  std::span<const TokenProbability> probabilities(uint32_t row) const override { return model_.probabilities(row); }
  [[nodiscard]] Status set_vision(const VisionPrompt& p) override { auto t=scheduler_.turn();return model_.set_vision(p); }
  [[nodiscard]] Result<bool> keep_vision() override { auto t=scheduler_.turn();return model_.keep_vision(); }
  [[nodiscard]] Status restore_vision(size_t end) override { auto t=scheduler_.turn();return model_.restore_vision(end); }
  [[nodiscard]] Status configure(const SamplingParams& p) override { auto t=scheduler_.turn();return model_.configure(p); }
  [[nodiscard]] Status force_token(std::optional<uint32_t> id) override {auto t=scheduler_.turn();return model_.force_token(id);}
  [[nodiscard]] Status constrain(const ByteGrammar* p) override { auto t=scheduler_.turn();return model_.constrain(p); }
  [[nodiscard]] Status feed(std::span<const uint32_t> p,size_t following) override {
    scheduler_.inactive(&model_);
    auto t=scheduler_.turn(SequenceScheduler::Work::prefill);return model_.feed(p,following);
  }
  [[nodiscard]] Result<size_t> feed_piece(std::span<const uint32_t> p,size_t following,
                                          size_t limit=SIZE_MAX) override {
    scheduler_.inactive(&model_);
    SequenceScheduler::FeedTask task{&model_,p,{}};
    const bool eligible=following && limit>=p.size() && p.size()>=8 && p.size()<=512 && model_.batch_group();
    SequenceScheduler::Turn t(scheduler_,SequenceScheduler::Work::prefill,eligible?&task:nullptr);
    if (task.result) return std::move(*task.result);
    if (t.prefill_limit()==512 && p.size()==1024 && limit>=p.size() && following) {
      if (const auto* group=model_.batch_group()) {
        ZERO_ASSIGN(done,model_.feed_layers(p,following,[&]{t.serve_steps(group);}));
        if (done) return p.size();
      }
    }
    return model_.feed_piece(p,following,std::min(limit,t.prefill_limit()));
  }
  [[nodiscard]] Result<int32_t> select(std::span<const uint32_t> p) override {
    if(p.size()==1&&model_.batch_group()) {
      ZERO_ASSIGN(known,scheduler_.execute({&model_,p[0],0,false}));
      if(known.size()!=1)return failure("invalid joint decode result",ErrorCode::internal);
      return int32_t(known[0]);
    }
    auto t=scheduler_.turn(SequenceScheduler::Work::step);return model_.select(p);
  }
  [[nodiscard]] Status rewind(uint32_t p) override { auto t=scheduler_.turn();return model_.rewind(p); }
  size_t prefill_chunk() const override { return model_.prefill_chunk(); }
  size_t prefill_piece(size_t count) const override { return model_.prefill_piece(count); }
  uint32_t draft_width() const override { return model_.draft_width(); }
  [[nodiscard]] Result<std::vector<uint32_t>> draft(uint32_t p) override { return draft(p,UINT32_MAX); }
  [[nodiscard]] Result<std::vector<uint32_t>> draft(uint32_t p,uint32_t maximum) override {
    if(model_.batch_group())return scheduler_.execute({&model_,p,std::min(maximum,model_.draft_width()),true});
    auto t=scheduler_.turn(SequenceScheduler::Work::step);
    if(!t.limits_drafts()&&maximum==UINT32_MAX)return model_.draft(p);
    return model_.draft(p,t.draft_limit(std::min(maximum,model_.draft_width())));
  }
  [[nodiscard]] Status checkpoint(bool end) override { auto t=scheduler_.turn();return model_.checkpoint(end); }
  [[nodiscard]] Status write_through() override { auto t=scheduler_.turn();return model_.write_through(); }
  [[nodiscard]] Status checkpoint_at(bool end,CheckpointRetention policy) override {
    auto t=scheduler_.turn();
    return model_.checkpoint_at(end,policy);
  }
  [[nodiscard]] Result<std::optional<GrowthTrace>> predict_growth(std::span<const uint32_t> p) const override {
    return model_.predict_growth(p);
  }
  void bind_growth(GrowthGuard* guard) override { model_.bind_growth(guard); }
  bool reclaim_growth() override { auto t=scheduler_.turn();return model_.reclaim_growth(); }
  [[nodiscard]] Result<size_t> trim_idle() override { auto t=scheduler_.turn();return model_.trim_idle(); }
  void observe_growth(GrowthTrace* trace) override { model_.observe_growth(trace); }
  size_t shared_checkpoint(SharedCheckpointProbe& view) const override {
    return model_.shared_checkpoint(view);
  }
  std::optional<size_t> local_checkpoint(std::span<const uint32_t> p) const override {
    return model_.local_checkpoint(p);
  }
  [[nodiscard]] Result<size_t> restore_checkpoint(std::span<const uint32_t> p,size_t beyond) override {
    auto t=scheduler_.turn();
    if(!timing_) return model_.restore_checkpoint(p,beyond);
    const auto choose=[&](size_t local,size_t shared) {
      return select_restore(p.size(),beyond,local,shared,*timing_);
    };
    // Restore invokes the selector synchronously. Borrow it to avoid a
    // heap allocation on every scheduler turn, including misses.
    return model_.restore_routed(p,beyond,std::cref(choose));
  }
  [[nodiscard]] Result<size_t> load_state(const std::string& path,std::span<const uint32_t> p) override {
    auto t=scheduler_.turn();return model_.load_state(path,p);
  }
  [[nodiscard]] Status save_state(const std::string& path) override { auto t=scheduler_.turn();return model_.save_state(path); }
  CheckpointUse checkpoint_use() const override { auto t=scheduler_.turn();return model_.checkpoint_use(); }
  Speculation speculation() const override { auto t=scheduler_.turn();return model_.speculation(); }
  void inactive() {scheduler_.inactive(&model_);}
 private:
  ServeModel& model_;
  SequenceScheduler& scheduler_;
  std::optional<ResumeTiming> timing_;
};
}

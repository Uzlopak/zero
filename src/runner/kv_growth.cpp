#include "runner/weights.hpp"
#include "runner/kv_write_transaction.hpp"
#include "core/memory.hpp"

namespace zero {
namespace {
// A device page may end partway through a row. Both admission and the
// transaction therefore ask the planner for physical bytes, not row counts.
KvWriteRequest extension(const ZePagedMemory& memory,size_t bytes) {
  const auto old=memory.committed();
  return {old,0,old,old,bytes,1,memory.commit_granule(),false,memory.reserved_bytes()};
}
}

Result<size_t> Qwen4ZeWeights::trim_idle(size_t end) {
  if (growth_guard_) return failure("invalid idle sequence range or active growth claim",ErrorCode::internal);
  return release_tail(end);
}

Result<size_t> Qwen4ZeWeights::release_tail(size_t end) {
  if (end<prefix_rows_ || end>positions_) return failure("invalid sequence end",ErrorCode::internal);
  // An active claim was sized against the pages already mapped up to its
  // horizon. Keeping them means that growth never exceeds the claim.
  if (growth_guard_) end=std::max(end,std::min(growth_guard_->end,positions_));
  size_t freed=0;
  for (auto& item:paged_) {
    auto& memory=*item.memory;
    const auto count=item.attention?end-prefix_rows_:end;
    const auto live=qwen4_state_range(item.rows,0,count,memory.buffer().size()).bytes;
    // Recorded graphs retain the first mapping. A row can span two
    // pages, so keep every page intersecting its actual byte range.
    const auto keep=std::max(memory.first_mapping_bytes(),live);
    const auto before=memory.committed();
    if (before>keep) ZERO_CHECK(memory.trim(keep));
    freed+=before-memory.committed();
  }
  return freed;
}

Result<size_t> Qwen4ZeWeights::growth_bytes(size_t end,size_t boundary) const {
  if (boundary>end || end>positions_) return failure("invalid growth horizon");
  std::vector<KvWriteRequest> requests;
  for (const auto& item:paged_) {
    const auto& memory=*item.memory;
    const auto count=item.attention?end-boundary:end;
    const auto bytes=qwen4_state_range(item.rows,0,count,memory.buffer().size()).bytes;
    if (bytes>memory.committed()) requests.push_back(extension(memory,bytes));
  }
  if (requests.empty()) return 0;
  ZERO_ASSIGN(plan,plan_kv_writes(requests,SIZE_MAX));
  return plan.allocation_bytes;
}

Status Qwen4ZeWeights::protect_growth(size_t end,size_t boundary) {
  auto* guard=growth_guard_;
  if (!guard || (end<guard->end && boundary==guard->boundary)) return {};
  if (boundary>end || end>positions_) return failure("invalid growth range");
  const auto base=end+std::min(guard->window,positions_-end);
  const auto horizon=std::max(guard->end,base+std::min(guard->drafts,positions_-base));
  ZERO_ASSIGN(bytes,growth_bytes(horizon,boundary));
  ZERO_CHECK(guard->resize(bytes));
  if (growth_trace_) ++growth_trace_->renewals;
  guard->end=horizon;
  guard->boundary=boundary;
  return {};
}

Result<GrowthTrace> Qwen4ZeWeights::predict_growth(size_t prompt,size_t shared,size_t drafts) const {
  if (!positions_ || prompt>positions_ || shared>prompt) return failure("invalid growth forecast range");
  GrowthTrace out;
  out.shared_rows=shared;
  for (const auto& item:paged_) out.committed+=item.memory->committed();
  const auto forecast=[&](size_t steps)->Result<GrowthTrace::Window> {
    const auto base=prompt+std::min(steps,positions_-prompt);
    const auto end=base+std::min(drafts,positions_-base);
    ZERO_ASSIGN(bytes,growth_bytes(end,shared));
    return GrowthTrace::Window{end,bytes,0};
  };
  ZERO_ASSIGN(first,forecast(1));
  ZERO_ASSIGN(window,forecast(32));
  out.step=first;
  out.window=window;
  return out;
}

// The scheduler serializes sibling writes. Only previously unmapped suffixes
// change during staging, so recorded addresses and all live rows stay valid.
class KvGrowth final : public KvWriteBackend {
 public:
  [[nodiscard]] Status add(Qwen4ZeWeights& weights,size_t end,size_t boundary) {
    if (!weights.positions_) return {};
    if (boundary>end || end>weights.positions_) return failure("sequence backing exceeds context");
    ZERO_CHECK(weights.protect_growth(end,boundary));
    const auto start=targets_.size();
    for (auto& item:weights.paged_) {
      auto& memory=*item.memory;
      const auto count=item.attention?end-boundary:end;
      const auto bytes=qwen4_state_range(item.rows,0,count,memory.buffer().size()).bytes;
      const auto old=memory.committed();
      if (bytes<=old) continue;
      requests_.push_back(extension(memory,bytes));
      targets_.push_back({&memory,old,bytes});
    }
    if (targets_.size()!=start) owners_.push_back({&weights,weights.prefix_,weights.prefix_rows_,end,start,targets_.size()});
    return {};
  }

  [[nodiscard]] Status run() {
    if (requests_.empty()) return {};
    return prepare_kv_write_transaction(requests_,SIZE_MAX,*this);
  }

 private:
  struct Target { ZePagedMemory* memory; size_t old,bytes; };
  struct Owner { Qwen4ZeWeights* weights; std::shared_ptr<const KvPrefix> prefix; uint32_t rows; size_t end,first,last,bytes=0; };
  std::vector<Owner> owners_;
  std::vector<Target> targets_;
  std::vector<KvWriteRequest> requests_;
  size_t attempted_=0;

  [[nodiscard]] Status check_current() override {
    for (const auto& owner:owners_)
      if (owner.weights->prefix_!=owner.prefix || owner.weights->prefix_rows_!=owner.rows)
        return failure("KV binding changed during growth");
    return {};
  }
  [[nodiscard]] Status reserve(const KvWritePlan& plan) override {
    size_t protected_bytes=0,unclaimed=plan.allocation_bytes;
    for (auto& owner:owners_) if (auto* guard=owner.weights->growth_guard_) {
      for (size_t i=owner.first;i<owner.last;++i) owner.bytes+=plan.buffers[i].allocation_bytes;
      if (owner.bytes>guard->remaining()) return failure("unreserved KV growth",ErrorCode::internal);
      unclaimed-=owner.bytes;
      protected_bytes=guard->protected_bytes();
    }
    ZERO_ASSIGN(free,available_memory());
    const auto spare=ZePagedMemory::minimum_free_bytes;
    if (free<spare || protected_bytes>free-spare || unclaimed>free-spare-protected_bytes)
      return failure("insufficient memory for the complete sequence write set",ErrorCode::unsupported);
    return {};
  }
  [[nodiscard]] Status allocate(size_t i,size_t bytes) override {
    auto& t=targets_[i];
    if (t.memory->committed()!=t.old || bytes>t.memory->reserved_bytes()-t.old)
      return failure("stale paged KV capacity");
    // A single commit may map several pages before failing.
    attempted_=i+1;
    return t.memory->commit(t.bytes);
  }
  [[nodiscard]] Status copy(size_t,const KvWriteCopy&) override {
    return failure("unexpected copy during fixed-address growth",ErrorCode::internal);
  }
  [[nodiscard]] Status drain() override { return {}; }
  [[nodiscard]] Status stage_binding(size_t i,const KvBufferWritePlan& plan) override {
    if (targets_[i].memory->committed()!=plan.private_capacity)
      return failure("paged KV backing differs from planned capacity",ErrorCode::internal);
    return {};
  }
  void observe(bool failed) const {
    for (const auto& owner:owners_) if (auto* trace=owner.weights->growth_trace_) {
      size_t now=0;
      for (const auto& item:owner.weights->paged_) now+=item.memory->committed();
      const auto extra=now-std::min(now,trace->committed);
      trace->peak=std::max(trace->peak,extra);
      for (auto* w:{&trace->step,&trace->window})
        if (owner.end<=w->end) w->peak=std::max(w->peak,extra);
      if (failed) ++trace->failures;
      else if (owner.weights->growth_guard_) trace->consumed+=owner.bytes;
    }
  }
  [[nodiscard]] Status publish() override {
    ZERO_CHECK(check_current());
    // A failed mapping rolls back all siblings. Only a complete, validated
    // transaction turns each owner's outstanding claim into physical pages.
    for (const auto& owner:owners_) if (auto* guard=owner.weights->growth_guard_)
      ZERO_CHECK(guard->consume(owner.bytes));
    observe(false);
    return {};
  }
  [[nodiscard]] Status rollback(bool) noexcept override {
    observe(true);
    Status result;
    while (attempted_) {
      auto& t=targets_[--attempted_];
      auto status=t.memory->trim(t.old);
      if (!status && result) result=std::move(status);
    }
    return result;
  }
};

Status Qwen4ZeWeights::prepare_writes(std::span<const StateWrite> writes) {
  KvGrowth growth;
  for (size_t i=0;i<writes.size();++i) {
    const auto [weights,begin,end]=writes[i];
    if (!weights || begin>end) return failure("invalid sequence write range");
    for (size_t j=0;j<i;++j)
      if (writes[j].weights==weights) return failure("duplicate sequence write target");
    const auto boundary=weights->prefix_rows_;
    if (weights->prefix_ ? !boundary || boundary>weights->prefix_->boundary() : boundary!=0)
      return failure("invalid active KV boundary");
    if (begin<boundary) return failure("write overlaps an immutable KV prefix");
    ZERO_CHECK(growth.add(*weights,end,boundary));
  }
  return growth.run();
}

// A restore supplies complete rows for the new layout. Reserve using its
// prospective split while the old binding and token history are still live.
Status Qwen4ZeWeights::prepare_restore(size_t end,size_t boundary) {
  KvGrowth growth;
  ZERO_CHECK(growth.add(*this,end,boundary));
  return growth.run();
}
}

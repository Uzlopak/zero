#include "runner/weights.hpp"
#include "runner/kv_write_transaction.hpp"
#include "core/memory.hpp"

namespace zero {
// The scheduler serializes sibling writes. Only previously unmapped suffixes
// change during staging, so recorded addresses and all live rows stay valid.
class KvGrowth final : public KvWriteBackend {
 public:
  [[nodiscard]] Status add(Qwen4ZeWeights& weights,size_t end,size_t boundary) {
    if (!weights.positions_) return {};
    if (boundary>end || end>weights.positions_) return failure("sequence backing exceeds context");
    const auto start=targets_.size();
    for (auto& item:weights.paged_) {
      auto& memory=*item.memory;
      const auto count=item.attention?end-boundary:end;
      const auto bytes=qwen4_state_range(item.rows,0,count,memory.buffer().size()).bytes;
      const auto old=memory.committed();
      if (bytes<=old) continue;
      // The planner sees a private physical byte range. A device page can
      // end partway through a KV row, including the first row of a new tail.
      requests_.push_back({old,0,old,old,bytes,1,memory.commit_granule(),false,memory.reserved_bytes()});
      targets_.push_back({&memory,old,bytes});
    }
    if (targets_.size()!=start) owners_.push_back({&weights,weights.prefix_,weights.prefix_rows_});
    return {};
  }

  [[nodiscard]] Status run() {
    if (requests_.empty()) return {};
    return prepare_kv_write_transaction(requests_,SIZE_MAX,*this);
  }

 private:
  struct Target { ZePagedMemory* memory; size_t old,bytes; };
  struct Owner { Qwen4ZeWeights* weights; std::shared_ptr<const KvPrefix> prefix; uint32_t rows; };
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
    ZERO_ASSIGN(free,available_memory());
    const auto spare=ZePagedMemory::minimum_free_bytes;
    if (free<spare || plan.allocation_bytes>free-spare)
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
  [[nodiscard]] Status publish() override { return check_current(); }
  [[nodiscard]] Status rollback(bool) noexcept override {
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

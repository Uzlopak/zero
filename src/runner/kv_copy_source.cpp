#include "runner/kv_copy_source.hpp"
#include "runner/kv_copy_range.hpp"

namespace zero {
struct KvCopySource {
  std::mutex mutex;
  KvCopyScope scope{};
  std::span<const KvState> states;
  size_t end=0;
};

void KvCopyOwner::retire() {
  if (auto old=std::move(source_)) {
    // Drain any batch borrowing these addresses before the first overwrite.
    const std::lock_guard lock(old->mutex);
    old->states={};
    old->end=0;
  }
}

std::weak_ptr<KvCopySource> KvCopyOwner::publish(KvCopyScope scope,std::span<const KvState> states,size_t end) {
  if (source_ && (scope!=source_->scope || states.data()!=source_->states.data() ||
                  states.size()!=source_->states.size() || end<source_->end)) retire();
  if (!source_) {
    source_=std::make_shared<KvCopySource>();
    source_->scope=scope;
    source_->states=states;
  }
  const std::lock_guard lock(source_->mutex);
  source_->end=end;
  return source_;
}

KvCopyPin::KvCopyPin(std::shared_ptr<KvCopySource> source):source_(std::move(source)),lock_(source_->mutex) {}

std::optional<KvCopyPin> KvCopyPin::acquire(const std::weak_ptr<KvCopySource>& ticket,KvCopyScope scope) {
  auto source=ticket.lock();
  if (!source || !scope.context || !scope.group || source->scope!=scope) return {};
  KvCopyPin pin(std::move(source));
  if (!pin.source_->end) return {};
  return pin;
}

Result<size_t> KvCopyPin::append(std::span<const KvState> target,size_t positions,
    size_t from,size_t to,std::vector<ZeCopyRegion>& transfers) const {
  if (!positions || from>to || to>source_->end || to>positions || target.size()!=source_->states.size())
    return failure("invalid device checkpoint boundary or layout");
  size_t total=0;
  for (size_t i=0;i<target.size();++i) {
    const auto& [name,dst]=target[i];
    const auto& [original,src]=source_->states[i];
    if (original!=name) return failure("device checkpoint state order mismatch");
    if (!attention(name)) continue;
    if (!src || !dst || src->mapped()==dst->mapped() || src->size()!=dst->size() || dst->size()%positions)
      return failure("invalid device checkpoint buffers");
    const auto rows=qwen4_state_rows(name,dst->size(),positions,1,1);
    ZERO_ASSIGN(range,kv_copy_range(rows,from,to,src->size(),dst->size(),size_t(2)<<20));
    if (!range.bytes) continue;
    transfers.push_back({{dst->data<uint8_t>()+range.offset,range.bytes},
                         {src->data<uint8_t>()+range.offset,range.bytes},range.bytes});
    total+=range.bytes;
  }
  return total;
}
}

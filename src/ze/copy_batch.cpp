#include "ze/copy_batch.hpp"
#include "ze/context.hpp"

namespace zero {
namespace {
[[nodiscard]] Status validate(const ZeCopyRegion& region) {
  const size_t n=region.bytes;
  const uintptr_t src=reinterpret_cast<uintptr_t>(region.source.data());
  const uintptr_t dst=reinterpret_cast<uintptr_t>(region.destination.data());
  if(!src || !dst || n>region.source.size() || n>region.destination.size() ||
     n>UINTPTR_MAX-src || n>UINTPTR_MAX-dst) return failure("invalid checkpoint transfer range");
  if(src<dst+n && dst<src+n) return failure("checkpoint transfer aliases itself");
  return {};
}
}

struct ZeCopyBatch::State {
  ze_context_handle_t owner{};
  ze_command_queue_handle_t queue{};
  ze_command_list_handle_t list{};
  ~State() {
    if(list) ze_release(zeCommandListDestroy,list);
    if(queue) ze_release(zeCommandQueueDestroy,queue);
  }

  [[nodiscard]] Status create(ZeContext& context) {
    owner=context.context();
    ze_command_queue_desc_t q{ZE_STRUCTURE_TYPE_COMMAND_QUEUE_DESC};
    q.ordinal=context.compute_ordinal();
    q.mode=ZE_COMMAND_QUEUE_MODE_ASYNCHRONOUS;
    ZERO_CHECK(ze_check(zeCommandQueueCreate(owner,context.device(),&q,&queue),"zeCommandQueueCreate"));
    ze_command_list_desc_t l{ZE_STRUCTURE_TYPE_COMMAND_LIST_DESC};
    l.commandQueueGroupOrdinal=q.ordinal;
    return ze_check(zeCommandListCreate(owner,context.device(),&l,&list),"zeCommandListCreate");
  }

  [[nodiscard]] Status transfer(std::span<const ZeCopyRegion> regions,std::stop_token cancel) {
    bool recorded=false;
    for(const auto& region:regions) {
      if(!region.bytes) continue;
      if(recorded && region.barrier_before)
        ZERO_CHECK(ze_check(zeCommandListAppendBarrier(list,nullptr,0,nullptr),"zeCommandListAppendBarrier"));
      ZERO_CHECK(ze_check(zeCommandListAppendMemoryCopy(list,region.destination.data(),region.source.data(),
                            region.bytes,nullptr,0,nullptr),"zeCommandListAppendMemoryCopy"));
      recorded=true;
    }
    ZERO_CHECK(ze_check(zeCommandListClose(list),"zeCommandListClose"));
    if(cancel.stop_requested()) return failure("checkpoint transfer cancelled");
    // A driver error may be reported after accepting work. Drain even on
    // failed submission, before returning borrowed blocks to their owners.
    auto sent=ze_check(zeCommandQueueExecuteCommandLists(queue,1,&list,nullptr),"zeCommandQueueExecuteCommandLists");
    auto done=ze_check(zeCommandQueueSynchronize(queue,UINT64_MAX),"zeCommandQueueSynchronize");
    if(!done) {
      ZERO_CHECK(ze_check(zeCommandQueueSynchronize(queue,UINT64_MAX),"drain checkpoint queue"));
      return done;
    }
    ZERO_CHECK(sent);
    if(cancel.stop_requested()) return failure("checkpoint transfer cancelled");
    return ze_check(zeCommandListReset(list),"zeCommandListReset");
  }
};

ZeCopyBatch::ZeCopyBatch() noexcept=default;
ZeCopyBatch::~ZeCopyBatch()=default;

Status ZeCopyBatch::run(ZeContext& context,std::span<const ZeCopyRegion> regions,std::stop_token cancel) {
  if(cancel.stop_requested()) return failure("checkpoint transfer cancelled");
  bool any=false;
  for(const auto& region:regions) if(region.bytes) {
    ZERO_CHECK(validate(region));
    any=true;
  }
  if(!any) return {};
  if(!state_) {
    auto state=std::make_unique<State>();
    ZERO_CHECK(state->create(context));
    state_=std::move(state);
  }
  if(state_->owner!=context.context()) return failure("checkpoint transfer changed context");
  auto status=state_->transfer(regions,cancel);
  if(!status) state_.reset();
  return status;
}
}

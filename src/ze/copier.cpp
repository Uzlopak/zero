#include "ze/copier.hpp"

#include <array>
#include <utility>

namespace zero {
struct ZeCopier::State {
  struct Slot {
    ZeBuffer memory;
    ze_event_handle_t done{};
    bool pending=false;
  };
  ze_command_list_handle_t list{};
  ze_event_pool_handle_t pool{};
  std::array<Slot,2> slots;
  size_t capacity=0, next=0;
  bool acquired=false;

  [[nodiscard]] Status finish(Slot& slot) {
    if (!slot.pending) return {};
    ZERO_CHECK(ze_check(zeEventHostSynchronize(slot.done,UINT64_MAX),"zeEventHostSynchronize"));
    ZERO_CHECK(ze_check(zeEventHostReset(slot.done),"zeEventHostReset"));
    slot.pending=false;
    return {};
  }
  ~State() {
    // The GPU may still be reading a slot, which the buffers below free.
    for (Slot& slot:slots)
      if (slot.pending) ze_release(zeEventHostSynchronize,slot.done,UINT64_MAX);
    for (Slot& slot:slots)
      if (slot.done) ze_release(zeEventDestroy,slot.done);
    if (pool) ze_release(zeEventPoolDestroy,pool);
    if (list) ze_release(zeCommandListDestroy,list);
  }
};

ZeCopier::ZeCopier() noexcept = default;
ZeCopier::~ZeCopier() = default;
ZeCopier::ZeCopier(ZeCopier&&) noexcept = default;
ZeCopier& ZeCopier::operator=(ZeCopier&&) noexcept = default;

Result<ZeCopier> ZeCopier::create(ZeContext& context, size_t bytes) {
  ZeCopier copier;
  copier.state_=std::make_unique<State>();
  State& state=*copier.state_;
  state.capacity=bytes;
  ze_command_queue_desc_t queue{ZE_STRUCTURE_TYPE_COMMAND_QUEUE_DESC};
  queue.ordinal=context.compute_ordinal();
  queue.mode=ZE_COMMAND_QUEUE_MODE_ASYNCHRONOUS;
  ZERO_CHECK(ze_check(zeCommandListCreateImmediate(context.context(),context.device(),&queue,&state.list),
                      "zeCommandListCreateImmediate"));
  ze_event_pool_desc_t pool{ZE_STRUCTURE_TYPE_EVENT_POOL_DESC};
  pool.flags=ZE_EVENT_POOL_FLAG_HOST_VISIBLE;
  pool.count=uint32_t(state.slots.size());
  ze_device_handle_t device=context.device();
  ZERO_CHECK(ze_check(zeEventPoolCreate(context.context(),&pool,1,&device,&state.pool),"zeEventPoolCreate"));
  for (uint32_t i=0;i<state.slots.size();++i) {
    State::Slot& slot=state.slots[i];
    ze_event_desc_t event{ZE_STRUCTURE_TYPE_EVENT_DESC};
    event.index=i;
    event.signal=ZE_EVENT_SCOPE_FLAG_HOST;
    ZERO_CHECK(ze_check(zeEventCreate(state.pool,&event,&slot.done),"zeEventCreate"));
    ZERO_ASSIGN(memory,ZeBuffer::create(context,bytes,ZeMemory::host));
    slot.memory=std::move(memory);
  }
  return copier;
}

size_t ZeCopier::capacity() const noexcept { return state_?state_->capacity:0; }

Result<std::span<uint8_t>> ZeCopier::acquire() {
  if (!state_) return failure("copier holds no staging",ErrorCode::internal);
  State::Slot& slot=state_->slots[state_->next];
  ZERO_CHECK(state_->finish(slot));
  state_->acquired=true;
  return std::span<uint8_t>(slot.memory.data<uint8_t>(),state_->capacity);
}

Status ZeCopier::submit(void* destination, size_t bytes) {
  if (!state_ || !state_->acquired) return failure("copy without a staging slot",ErrorCode::internal);
  if (!bytes || bytes>state_->capacity) return failure("copy does not fit a staging slot",ErrorCode::internal);
  State::Slot& slot=state_->slots[state_->next];
  ZERO_CHECK(ze_check(zeCommandListAppendMemoryCopy(state_->list,destination,slot.memory.mapped(),bytes,slot.done,0,nullptr),
                      "zeCommandListAppendMemoryCopy"));
  slot.pending=true;
  state_->acquired=false;
  state_->next=(state_->next+1)%state_->slots.size();
  return {};
}

Status ZeCopier::wait() {
  if (!state_) return {};
  for (State::Slot& slot:state_->slots) ZERO_CHECK(state_->finish(slot));
  return {};
}
}

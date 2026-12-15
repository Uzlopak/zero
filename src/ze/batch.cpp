#include "ze/batch_state.hpp"
#include <algorithm>
#include <cstring>
#include <limits>

namespace zero {
Result<ZeBatch> ZeBatch::create(ZeContext& ctx, uint32_t capacity) {
  if (!capacity) return failure("batch capacity is zero");
  ZeBatch batch;
  batch.state_=std::make_unique<State>();
  State& state=*batch.state_;
  state.ctx=&ctx;
  state.capacity=capacity;
  ze_device_handle_t device=ctx.device();
  ze_command_list_desc_t list{ZE_STRUCTURE_TYPE_COMMAND_LIST_DESC};
  list.commandQueueGroupOrdinal=ctx.compute_ordinal();
  ZERO_CHECK(ze_check(zeCommandListCreate(ctx.context(),device,&list,&state.list),"zeCommandListCreate"));
  ZERO_CHECK(ze_check(zeCommandListCreate(ctx.context(),device,&list,&state.timed),"zeCommandListCreate"));
  ze_command_queue_desc_t queue{ZE_STRUCTURE_TYPE_COMMAND_QUEUE_DESC};
  queue.ordinal=ctx.compute_ordinal();
  queue.mode=ZE_COMMAND_QUEUE_MODE_ASYNCHRONOUS;
  state.queue=std::make_shared<State::Queue>();
  ZERO_CHECK(ze_check(zeCommandQueueCreate(ctx.context(),device,&queue,&state.queue->handle),"zeCommandQueueCreate"));
  return batch;
}

ZeBatch::~ZeBatch() = default;
ZeBatch::ZeBatch(ZeBatch&&) noexcept = default;
ZeBatch& ZeBatch::operator=(ZeBatch&&) noexcept = default;

Status ZeBatch::usable() const {
  if (!state_) return failure("batch was moved from");
  if (broken_) return failure("batch is unusable: an earlier add() failed while recording");
  return {};
}

Status ZeBatch::prepare() {
  ZERO_CHECK(usable());
  if (prepared_) return failure("batch is already prepared");
  if (names_.empty()) return failure("batch has no dispatches");
  ZERO_CHECK(ze_check(zeCommandListClose(state_->list),"zeCommandListClose"));
  ZERO_CHECK(ze_check(zeCommandListClose(state_->timed),"zeCommandListClose"));
  prepared_=true;
  return {};
}

Status ZeBatch::hold() {
  ZERO_CHECK(usable());
  if (prepared_) return failure("batch is already prepared");
  State& state=*state_;
  if (state.hold) return failure("batch already holds");
  ze_event_pool_desc_t pool{ZE_STRUCTURE_TYPE_EVENT_POOL_DESC};
  pool.flags=ZE_EVENT_POOL_FLAG_HOST_VISIBLE;
  pool.count=1;
  ze_device_handle_t device=state.ctx->device();
  ZERO_CHECK(ze_check(zeEventPoolCreate(state.ctx->context(),&pool,1,&device,&state.hold_pool),"zeEventPoolCreate"));
  // The host signals; the GPU's wait invalidates its caches up to host scope, so it reads what the host
  // wrote to shared memory before release().
  ze_event_desc_t description{ZE_STRUCTURE_TYPE_EVENT_DESC};
  description.signal=ZE_EVENT_SCOPE_FLAG_HOST;
  description.wait=ZE_EVENT_SCOPE_FLAG_HOST;
  ZERO_CHECK(ze_check(zeEventCreate(state.hold_pool,&description,&state.hold),"zeEventCreate"));
  for (const auto list:{state.list,state.timed})
    ZERO_CHECK(ze_check(zeCommandListAppendWaitOnEvents(list,1,&state.hold),"zeCommandListAppendWaitOnEvents"));
  return {};
}
}

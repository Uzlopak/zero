#include "ze/batch_state.hpp"
#include <algorithm>
#include <cstring>
#include <limits>

namespace zero {
Result<ZeBatch> ZeBatch::create(ZeContext& ctx, uint32_t capacity, bool conditional) {
  if (!capacity) return failure("batch capacity is zero");
  ZeBatch batch;
  batch.state_=std::make_unique<State>();
  State& state=*batch.state_;
  state.ctx=&ctx;
  state.capacity=capacity;
  ze_device_handle_t device=ctx.device();
  if (conditional) {
    ZERO_ASSIGN(service,ZeConditional::create(ctx));
    state.conditional=std::move(service);
  }
  ZERO_CHECK(state.open_lists());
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
  ZERO_CHECK(ze_usable());
  if (broken_) return failure("batch is unusable: an earlier operation failed while recording");
  return {};
}

Status ZeBatch::prepare() {
  ZERO_CHECK(usable());
  if (prepared_) return failure("batch is already prepared");
  if (names_.empty()) return failure("batch has no dispatches");
  broken_=true;
  ZERO_CHECK(state_->close_lists(true));
  broken_=false;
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
  for (const auto list:{state.plain.back(),state.timed.back()})
    ZERO_CHECK(ze_check(zeCommandListAppendWaitOnEvents(list,1,&state.hold),"zeCommandListAppendWaitOnEvents"));
  return {};
}

Status ZeBatch::retain(const ZeContext& context,std::shared_ptr<const void> storage) {
  ZERO_CHECK(usable());
  if (prepared_ || !storage || state_->ctx!=&context)
    return failure("expected live storage from the recording context");
  state_->pins.push_back(std::move(storage));
  return {};
}

Status ZeBatch::use(ZeBatchResource& resource) {
  ZERO_CHECK(usable());
  if (prepared_ || !state_->conditional || (state_->resource && state_->resource!=&resource))
    return failure("expected one resource per conditional batch while recording");
  state_->resource=&resource;
  return {};
}

Status ZeBatch::predicated(const ZeBuffer& hit) const {
  ZERO_CHECK(usable());
  if (prepared_) return failure("batch is already prepared");
  if (!state_->conditional) return failure("on_miss requires a conditional batch");
  if (!hit.mapped() || hit.size()<4 || reinterpret_cast<uintptr_t>(hit.mapped())%4)
    return failure("on_miss requires an aligned predicate word");
  if (state_->pinned) return failure("on_miss and if_missed blocks do not nest");
  return {};
}

Status ZeBatch::on_miss(const ZeBuffer& hit,std::function<Status()> service,std::function<bool()> needs_idle,
                        std::function<Status()> during) {
  ZERO_CHECK(predicated(hit));
  if (!service) return failure("on_miss requires a service");
  State& state=*state_;
  const bool split=bool(needs_idle);
  broken_=true;
  ZERO_CHECK(state.make_room());
  ZERO_CHECK(state.flush_device());
  ZERO_CHECK(state.conditional->request(state.plain.back(),state.timed.back(),hit,std::move(service),
                                        std::move(needs_idle)));
  broken_=false;
  if (during) {
    state.pinned=true;
    const Status recorded=during();
    state.pinned=false;
    if (!recorded) broken_=true;
    ZERO_CHECK(recorded);
  }
  broken_=true;
  ZERO_CHECK(state.conditional->await(state.plain.back(),state.timed.back(),hit,state.plain.size()));
  if (split) {
    ZERO_CHECK(state.close_lists(false));
    ZERO_CHECK(state.open_lists());
    state.segment_size=0;
  }
  broken_=false;
  return {};
}

Status ZeBatch::if_missed(const ZeBuffer& hit,std::function<Status()> record) {
  ZERO_CHECK(predicated(hit));
  if (!record) return failure("if_missed requires dispatches to record");
  State& state=*state_;
  broken_=true;
  ZERO_CHECK(state.make_room());
  ZERO_CHECK(state.conditional->skip(state.plain.back(),state.timed.back(),hit));
  broken_=false;
  state.pinned=skipping_=true;
  const Status recorded=record();
  state.pinned=skipping_=false;
  if (!recorded) broken_=true;
  ZERO_CHECK(recorded);
  broken_=true;
  ZERO_CHECK(state.conditional->land(state.plain.back(),state.timed.back()));
  broken_=false;
  return {};
}

Status ZeBatch::State::flush_device() {
  // A barrier that signals at host scope writes the GPU's caches back, so the command streamer reads the
  // arguments a kernel wrote (a plain barrier or a ranges barrier did not); the reset leaves the event
  // ready for the next run.
  if (!flush) {
    ze_event_pool_desc_t pool{ZE_STRUCTURE_TYPE_EVENT_POOL_DESC};
    pool.flags=ZE_EVENT_POOL_FLAG_HOST_VISIBLE;
    pool.count=1;
    ze_device_handle_t device=ctx->device();
    ZERO_CHECK(ze_check(zeEventPoolCreate(ctx->context(),&pool,1,&device,&flush_pool),"zeEventPoolCreate"));
    ze_event_desc_t host_scope{ZE_STRUCTURE_TYPE_EVENT_DESC};
    host_scope.signal=ZE_EVENT_SCOPE_FLAG_HOST;
    ZERO_CHECK(ze_check(zeEventCreate(flush_pool,&host_scope,&flush),"zeEventCreate"));
  }
  for (const auto target:{plain.back(),timed.back()}) {
    ZERO_CHECK(ze_check(zeCommandListAppendBarrier(target,flush,0,nullptr),"zeCommandListAppendBarrier"));
    ZERO_CHECK(ze_check(zeCommandListAppendEventReset(target,flush),"zeCommandListAppendEventReset"));
  }
  return {};
}

Status ZeBatch::State::open_lists() {
  ze_command_list_desc_t desc{ZE_STRUCTURE_TYPE_COMMAND_LIST_DESC};
  desc.commandQueueGroupOrdinal=ctx->compute_ordinal();
  ze_mutable_command_list_exp_desc_t mutable_list{ZE_STRUCTURE_TYPE_MUTABLE_COMMAND_LIST_EXP_DESC};
  if (conditional) desc.pNext=&mutable_list;
  for (auto lists:{&plain,&timed}) {
    ze_command_list_handle_t list{};
    ZERO_CHECK(ze_check(zeCommandListCreate(ctx->context(),ctx->device(),&desc,&list),"zeCommandListCreate"));
    lists->push_back(list);
    if (conditional && lists->size()>1) ZERO_CHECK(conditional->guard(list));
  }
  return {};
}

Status ZeBatch::State::close_lists(bool last) {
  for (auto list:{plain.back(),timed.back()}) {
    if (conditional) ZERO_CHECK(conditional->close(list,last));
    ZERO_CHECK(ze_check(zeCommandListClose(list),"zeCommandListClose"));
  }
  return {};
}

Status ZeBatch::State::make_room() {
  if (segment_size>96) {
    ZERO_CHECK(close_lists(false));
    ZERO_CHECK(open_lists());
    segment_size=0;
  }
  ++segment_size;
  return {};
}

Status ZeBatch::State::next_step() {
  // Intel's experimental labels patch offsets within a single native command buffer. Leave
  // ample room for timed dispatches and branches in its 1 MiB default. Submit all lists together.
  if (conditional && ++segment_size>128 && !pinned) {
    ZERO_CHECK(close_lists(false));
    ZERO_CHECK(open_lists());
    segment_size=1;
  }
  return {};
}
}

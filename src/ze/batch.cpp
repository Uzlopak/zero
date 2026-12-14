#include "ze/batch.hpp"
#include <algorithm>
#include <cstring>
#include <limits>
#include <utility>

namespace zero {
struct ZeBatch::State {
  ZeContext* ctx{};
  uint32_t capacity{};
  ze_event_pool_handle_t hold_pool{}, flush_pool{};
  // The dispatches' timestamp events, kBlock to a pool: pools are made as dispatches are added, so a generous
  // capacity costs no memory.
  static constexpr uint32_t kBlock=64;
  std::vector<ze_event_pool_handle_t> pools;
  ze_event_handle_t hold{};   // host-signalled, see ZeBatch::hold
  ze_event_handle_t flush{};  // signalled at host scope before a GPU-written gate's dispatches, see ZeGate
  // The same dispatches twice: plain, and timed with an event per dispatch for profiling. Events cost Qwen4
  // decode about 6% (a host reset each before submission and a timestamp write after each kernel), so runs
  // without profiling execute the plain list.
  ze_command_list_handle_t list{}, timed{};
  ze_command_queue_handle_t queue{};
  std::vector<ze_event_handle_t> events;
  ZeQueries queries;
  std::vector<zet_metric_query_handle_t> counted;  // per dispatch; null: not counted
  ~State() {
    for (auto event : events) zeEventDestroy(event);
    if (hold) zeEventDestroy(hold);
    if (hold_pool) zeEventPoolDestroy(hold_pool);
    if (flush) zeEventDestroy(flush);
    if (flush_pool) zeEventPoolDestroy(flush_pool);
    if (queue) zeCommandQueueDestroy(queue);
    if (list) zeCommandListDestroy(list);
    if (timed) zeCommandListDestroy(timed);
    for (auto pool : pools) zeEventPoolDestroy(pool);
  }
};

Result<ZeGate> ZeGate::create(ZeContext& ctx, bool on_gpu, uint32_t slots) {
  if (!slots || (on_gpu && slots!=kSlots)) return failure("unsupported gate size");
  ZeGate gate;
  gate.on_gpu=on_gpu;
  gate.slots=slots;
  ZERO_ASSIGN(args,ZeBuffer::create(ctx,size_t(slots)*kStrideBytes,on_gpu?ZeMemory::device:ZeMemory::shared));
  ZERO_ASSIGN(grids,ZeBuffer::create(ctx,size_t(slots)*kStrideBytes));
  gate.args=std::move(args);
  gate.grids=std::move(grids);
  return gate;
}
void ZeGate::open() const { std::memcpy(args.mapped(),grids.mapped(),args.size()); }
void ZeGate::close() const { std::memset(args.mapped(),0,args.size()); }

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
  ZERO_CHECK(ze_check(zeCommandQueueCreate(ctx.context(),device,&queue,&state.queue),"zeCommandQueueCreate"));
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

Status ZeBatch::add(std::string name, const ZeKernel& kernel, std::array<uint32_t,3> grid,
                    std::array<uint32_t,3> group, std::initializer_list<ZeArg> arguments, bool wait) {
  ZERO_CHECK(usable());
  if (prepared_) return failure("batch is already prepared");
  State& state=*state_;
  if (names_.size()>=state.capacity) return failure("batch capacity exceeded");
  if (arguments.size()!=kernel.info().argument_count)
    return failure(name+": kernel "+kernel.info().name+" takes "+std::to_string(kernel.info().argument_count)+
                   " arguments, got "+std::to_string(arguments.size()));
  if (gate_ && gate_->used>=gate_->slots) return failure("gate has no free slot");
  ZERO_CHECK(ze_check(zeKernelSetGroupSize(kernel.handle(),group[0],group[1],group[2]),"zeKernelSetGroupSize"));
  uint32_t index=0;
  uint64_t weights=0;
  for (const ZeArg& argument : arguments) {
    if (argument.buffer()) {
      if (argument.offset()>=argument.buffer()->size()) return failure(name+": a buffer argument is empty or starts past its end");
      const void* pointer=static_cast<const char*>(argument.buffer()->mapped())+argument.offset();
      ZERO_CHECK(ze_check(zeKernelSetArgumentValue(kernel.handle(),index,sizeof pointer,&pointer),"zeKernelSetArgumentValue"));
    } else {
      const uint32_t word=argument.word();
      ZERO_CHECK(ze_check(zeKernelSetArgumentValue(kernel.handle(),index,sizeof word,&word),"zeKernelSetArgumentValue"));
    }
    weights+=argument.weight_bytes();
    ++index;
  }
  // From here on a failure leaves the command lists, the events and the gate out of step.
  broken_=true;
  const uint32_t made=uint32_t(state.events.size());
  if (made==state.pools.size()*State::kBlock) {
    ze_event_pool_desc_t pool{ZE_STRUCTURE_TYPE_EVENT_POOL_DESC};
    pool.flags=ZE_EVENT_POOL_FLAG_HOST_VISIBLE|ZE_EVENT_POOL_FLAG_KERNEL_TIMESTAMP;
    pool.count=std::min(State::kBlock,state.capacity-made);
    ze_device_handle_t device=state.ctx->device();
    ze_event_pool_handle_t added{};
    ZERO_CHECK(ze_check(zeEventPoolCreate(state.ctx->context(),&pool,1,&device,&added),"zeEventPoolCreate"));
    state.pools.push_back(added);
  }
  ze_event_handle_t event{};
  ze_event_desc_t description{ZE_STRUCTURE_TYPE_EVENT_DESC};
  description.index=made%State::kBlock;
  description.signal=ZE_EVENT_SCOPE_FLAG_HOST;
  ZERO_CHECK(ze_check(zeEventCreate(state.pools.back(),&description,&event),"zeEventCreate"));
  state.events.push_back(event);
  if (gate_ && flush_gate_) {
    // A barrier that signals at host scope writes the GPU's caches back, so the command streamer reads the
    // arguments a kernel wrote (a plain barrier or a ranges barrier did not); the reset leaves the event
    // ready for the next run.
    if (!state.flush) {
      ze_event_pool_desc_t pool{ZE_STRUCTURE_TYPE_EVENT_POOL_DESC};
      pool.flags=ZE_EVENT_POOL_FLAG_HOST_VISIBLE;
      pool.count=1;
      ze_device_handle_t device=state.ctx->device();
      ZERO_CHECK(ze_check(zeEventPoolCreate(state.ctx->context(),&pool,1,&device,&state.flush_pool),"zeEventPoolCreate"));
      ze_event_desc_t host_scope{ZE_STRUCTURE_TYPE_EVENT_DESC};
      host_scope.signal=ZE_EVENT_SCOPE_FLAG_HOST;
      ZERO_CHECK(ze_check(zeEventCreate(state.flush_pool,&host_scope,&state.flush),"zeEventCreate"));
    }
    for (const auto list:{state.list,state.timed}) {
      ZERO_CHECK(ze_check(zeCommandListAppendBarrier(list,state.flush,0,nullptr),"zeCommandListAppendBarrier"));
      ZERO_CHECK(ze_check(zeCommandListAppendEventReset(list,state.flush),"zeCommandListAppendEventReset"));
    }
    flush_gate_=false;
  }
  // A counter query counts the whole GPU, so only a dispatch that already runs alone gets one; nothing is
  // reordered or held back for it. A query that cannot be made leaves the dispatch without counters.
  const ZeMetrics* metrics=state.ctx->metrics();
  const bool alone=wait && (waits_.empty() || waits_.back());
  zet_metric_query_handle_t query{};
  if (metrics && alone)
    if (auto made_query=state.queries.make(*metrics)) query=*made_query;
  if (query)
    ZERO_CHECK(ze_check(zetCommandListAppendMetricQueryBegin(state.timed,query),"zetCommandListAppendMetricQueryBegin"));
  if (gate_) {
    const size_t offset=size_t(gate_->used++)*ZeGate::kStrideBytes;
    std::memcpy(static_cast<char*>(gate_->grids.mapped())+offset,grid.data(),sizeof(ze_group_count_t));
    if (!gate_->on_gpu) std::memcpy(static_cast<char*>(gate_->args.mapped())+offset,grid.data(),sizeof(ze_group_count_t));
    const auto* count=reinterpret_cast<const ze_group_count_t*>(static_cast<const char*>(gate_->args.mapped())+offset);
    for (const auto& [list,signal]:{std::pair{state.list,ze_event_handle_t{}},{state.timed,event}})
      ZERO_CHECK(ze_check(zeCommandListAppendLaunchKernelIndirect(list,kernel.handle(),count,signal,0,nullptr),
                          "zeCommandListAppendLaunchKernelIndirect"));
  } else {
    const ze_group_count_t count{grid[0],grid[1],grid[2]};
    for (const auto& [list,signal]:{std::pair{state.list,ze_event_handle_t{}},{state.timed,event}})
      ZERO_CHECK(ze_check(zeCommandListAppendLaunchKernel(list,kernel.handle(),&count,signal,0,nullptr),
                          "zeCommandListAppendLaunchKernel"));
  }
  if (wait)
    for (const auto list:{state.list,state.timed})
      ZERO_CHECK(ze_check(zeCommandListAppendBarrier(list,nullptr,0,nullptr),"zeCommandListAppendBarrier"));
  if (query)
    ZERO_CHECK(ze_check(zetCommandListAppendMetricQueryEnd(state.timed,query,nullptr,0,nullptr),
                        "zetCommandListAppendMetricQueryEnd"));
  state.counted.push_back(query);
  broken_=false;
  DispatchLaunch shape{grid,group,kernel.info().local_bytes,kernel.info().registers,kernel.info().subgroup_size};
  shape.indirect=gate_ && gate_->on_gpu;
  shape.spill_bytes=kernel.info().spill_bytes;
  shape.beside=metrics && !alone;
  shape.occupancy=occupancy_percent(shape,state.ctx->threads());
  shapes_.push_back(shape);
  names_.push_back(std::move(name));
  sections_.push_back(section_);
  waits_.push_back(wait);
  weight_bytes_.push_back(weights);
  launch_.push_back(gate_ && !gate_->on_gpu ? reinterpret_cast<const uint32_t*>(
      static_cast<const char*>(gate_->args.mapped())+size_t(gate_->used-1)*ZeGate::kStrideBytes) : nullptr);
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

Status ZeBatch::run(bool profile) {
  ZERO_CHECK(start(profile));
  ZERO_CHECK(release());
  return finish();
}

Status ZeBatch::run_all(std::span<ZeBatch> batches) {
  if (batches.empty() || batches.size()>UINT32_MAX) return failure("invalid batch group size");
  std::vector<ze_command_list_handle_t> lists;
  lists.reserve(batches.size());
  // Validate the entire group before submitting anything. A final barrier in each
  // list orders the next list's accesses to the same device scratch buffers.
  for (auto& batch:batches) {
    ZERO_CHECK(batch.usable());
    if (!batch.prepared_ || batch.started_ || batch.state_->hold || !batch.waits_.back())
      return failure("grouped batches must be prepared, idle, unheld and end in a barrier");
    if (batch.state_->ctx!=batches.front().state_->ctx) return failure("grouped batches must share a context");
    lists.push_back(batch.state_->list);
  }
  const auto queue=batches.front().state_->queue;
  ZERO_CHECK(ze_check(zeCommandQueueExecuteCommandLists(queue,uint32_t(lists.size()),lists.data(),nullptr),
                      "zeCommandQueueExecuteCommandLists"));
  for (auto& batch:batches) batch.profiled_=false;
  return ze_check(zeCommandQueueSynchronize(queue,std::numeric_limits<uint64_t>::max()),
                   "zeCommandQueueSynchronize");
}

Status ZeBatch::start(bool profile) {
  ZERO_CHECK(usable());
  if (!prepared_) return failure("batch is not prepared");
  if (started_) return failure("batch is already running");
  State& state=*state_;
  if (profile)
    for (auto event : state.events) ZERO_CHECK(ze_check(zeEventHostReset(event),"zeEventHostReset"));
  if (profile) ZERO_CHECK(state.queries.reset());
  if (state.hold) ZERO_CHECK(ze_check(zeEventHostReset(state.hold),"zeEventHostReset"));
  ze_command_list_handle_t list=profile?state.timed:state.list;
  ZERO_CHECK(ze_check(zeCommandQueueExecuteCommandLists(state.queue,1,&list,nullptr),
                      "zeCommandQueueExecuteCommandLists"));
  started_=true;
  profiled_=false;
  profiling_=profile;
  return {};
}

Status ZeBatch::release() {
  ZERO_CHECK(usable());
  if (!started_) return failure("batch is not running");
  if (!state_->hold) return {};
  return ze_check(zeEventHostSignal(state_->hold),"zeEventHostSignal");
}

Status ZeBatch::finish() {
  ZERO_CHECK(usable());
  if (!started_) return failure("batch is not running");
  const Status done=ze_check(zeCommandQueueSynchronize(state_->queue,std::numeric_limits<uint64_t>::max()),
                             "zeCommandQueueSynchronize");
  started_=false;
  ZERO_CHECK(done);
  profiled_=profiling_;
  if (DispatchTrace* trace=DispatchTrace::current(); trace && profiled_) {
    ZERO_ASSIGN(times,timings());
    std::vector<DispatchInfo> dispatches;
    for (size_t i=0;i<names_.size();++i) dispatches.push_back({names_[i],sections_[i],waits_[i],shapes_[i]});
    std::vector<DispatchCounters> counters(names_.size());
    if (const ZeMetrics* metrics=state_->ctx->metrics())
      for (size_t i=0;i<names_.size();++i) {
        const bool skipped=launch_[i] && !launch_[i][0];
        if (!state_->counted[i] || skipped || !(times.dispatch_ms[i]>0)) continue;
        // Counters that cannot be read are left out; the run itself succeeded.
        if (auto read=metrics->read(state_->counted[i])) counters[i]=*read;
      }
    trace->add(state_.get(),dispatches,times.dispatch_ms,times.dispatch_weight_bytes,times.dispatch_start_ms,counters);
    trace->note(state_->ctx->metrics_note());
  }
  return {};
}

ZeBatch::Times ZeBatch::times_from(const std::vector<std::pair<uint64_t,uint64_t>>& spans, uint32_t bits, double tick_ns) {
  const uint64_t mask=bits>=64 ? ~uint64_t(0) : (uint64_t(1)<<bits)-1, half=mask/2;
  const double to_ms=tick_ns*1e-6;
  // A skipped dispatch reports an empty span.
  const auto ran=[&](const auto& span) {
    const uint64_t length=(span.second-span.first)&mask;
    return length && length<=half;
  };
  // Starts are placed around the first one that ran, at most half the counter's range away, so a wrap cancels.
  uint64_t reference=0;
  for (const auto& span : spans)
    if (ran(span)) { reference=span.first; break; }
  const auto offset=[&](uint64_t tick) {
    const uint64_t ahead=(tick-reference)&mask;
    return ahead<=half ? int64_t(ahead) : -int64_t((reference-tick)&mask);
  };
  int64_t first=0, last=0;
  for (const auto& span : spans)
    if (ran(span)) {
      first=std::min(first,offset(span.first));
      last=std::max(last,offset(span.first)+int64_t((span.second-span.first)&mask));
    }
  Times times;
  for (const auto& span : spans) {
    const bool did=ran(span);
    times.dispatch_ms.push_back(did ? double((span.second-span.first)&mask)*to_ms : 0.0);
    times.dispatch_start_ms.push_back(did ? double(offset(span.first)-first)*to_ms : 0.0);
  }
  times.total_ms=double(last-first)*to_ms;
  return times;
}

Result<ZeBatch::Times> ZeBatch::timings() const {
  ZERO_CHECK(usable());
  if (!profiled_) return failure("the last run was not profiled");
  const ZeContext& ctx=*state_->ctx;
  std::vector<std::pair<uint64_t,uint64_t>> spans;
  for (auto event : state_->events) {
    ze_kernel_timestamp_result_t stamp{};
    ZERO_CHECK(ze_check(zeEventQueryKernelTimestamp(event,&stamp),"zeEventQueryKernelTimestamp"));
    spans.emplace_back(stamp.global.kernelStart,stamp.global.kernelEnd);
  }
  Times times=times_from(spans,ctx.timestamp_valid_bits(),ctx.timer_resolution_ns());
  // A zero grid still has a span (its launch), so a skipped dispatch shows in the gate, not the timestamps.
  for (size_t i=0;i<spans.size();++i)
    times.dispatch_weight_bytes.push_back(launch_[i] && !launch_[i][0] ? 0 : weight_bytes_[i]);
  return times;
}
}

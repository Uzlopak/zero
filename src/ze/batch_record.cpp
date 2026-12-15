#include "ze/batch_state.hpp"
#include <algorithm>
#include <cstring>
#include <limits>

namespace zero {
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
  if (gate_ && (!gate_->args.mapped() || !gate_->grids.mapped() ||
      gate_->args.size()/ZeGate::kStrideBytes<gate_->slots || gate_->grids.size()/ZeGate::kStrideBytes<gate_->slots))
    return failure("invalid or moved-from gate");
  uint64_t weights=0;
  for (const ZeArg& argument : arguments) {
    ZERO_CHECK(argument.validate());
    if (gate_ && gate_->on_gpu && argument.buffer()) {
      const auto pointer=reinterpret_cast<uintptr_t>(argument.buffer()->mapped())+argument.offset();
      const auto base=reinterpret_cast<uintptr_t>(gate_->args.mapped());
      if (pointer>=base && pointer-base<gate_->args.size())
        return failure("a GPU gate producer must be recorded outside its own gate");
    }
    if (argument.weight_bytes()>UINT64_MAX-weights) return failure("dispatch weight traffic overflows");
    weights+=argument.weight_bytes();
  }
  ZERO_CHECK(ze_check(zeKernelSetGroupSize(kernel.handle(),group[0],group[1],group[2]),"zeKernelSetGroupSize"));
  uint32_t index=0;
  for (const ZeArg& argument : arguments) {
    if (argument.buffer()) {
      if (argument.offset()>=argument.buffer()->size()) return failure(name+": a buffer argument is empty or starts past its end");
      const void* pointer=static_cast<const char*>(argument.buffer()->mapped())+argument.offset();
      ZERO_CHECK(ze_check(zeKernelSetArgumentValue(kernel.handle(),index,sizeof pointer,&pointer),"zeKernelSetArgumentValue"));
    } else {
      const uint32_t word=argument.word();
      ZERO_CHECK(ze_check(zeKernelSetArgumentValue(kernel.handle(),index,sizeof word,&word),"zeKernelSetArgumentValue"));
    }
    ++index;
  }
  // Recording failures can leave command lists and events out of step; commit the external gate only on success.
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
    const size_t offset=size_t(gate_->used)*ZeGate::kStrideBytes;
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
  if (gate_) {
    const size_t offset=size_t(gate_->used)*ZeGate::kStrideBytes;
    std::memcpy(static_cast<char*>(gate_->grids.mapped())+offset,grid.data(),sizeof(ze_group_count_t));
    if (!gate_->on_gpu) std::memcpy(static_cast<char*>(gate_->args.mapped())+offset,grid.data(),sizeof(ze_group_count_t));
    ++gate_->used;
  }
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
}

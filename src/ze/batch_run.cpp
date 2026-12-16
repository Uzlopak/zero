#include "ze/batch_state.hpp"
#include <algorithm>
#include <cstring>
#include <limits>

namespace zero {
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
    if (batch.state_->conditional) return failure("grouped batches cannot issue host requests");
    if (!batch.prepared_ || batch.started_ || batch.state_->hold || !batch.waits_.back())
      return failure("grouped batches must be prepared, idle, unheld and end in a barrier");
    if (batch.state_->ctx!=batches.front().state_->ctx) return failure("grouped batches must share a context");
    lists.push_back(batch.state_->plain.front());
  }
  const auto queue=batches.front().state_->queue;
  ZERO_CHECK(ze_check(zeCommandQueueExecuteCommandLists(queue->handle,uint32_t(lists.size()),lists.data(),nullptr),
                      "zeCommandQueueExecuteCommandLists"));
  for (auto& batch:batches) {
    batch.profiled_=false; batch.profiling_=false; batch.started_=true;
    batch.state_->pending=true; batch.state_->group_queue=queue;
  }
  const Status done=ze_check(zeCommandQueueSynchronize(queue->handle,std::numeric_limits<uint64_t>::max()),
                              "zeCommandQueueSynchronize");
  if (done) for (auto& batch:batches) {
    batch.started_=false; batch.state_->pending=false; batch.state_->group_queue.reset();
  }
  return done;
}

Status ZeBatch::start(bool profile) {
  ZERO_CHECK(usable());
  if (!prepared_) return failure("batch is not prepared");
  if (started_) return failure("batch is already running");
  State& state=*state_;
  profiled_=false;
  if (profile)
    for (auto event : state.events) ZERO_CHECK(ze_check(zeEventHostReset(event),"zeEventHostReset"));
  if (profile) ZERO_CHECK(state.queries.reset());
  if (state.hold) ZERO_CHECK(ze_check(zeEventHostReset(state.hold),"zeEventHostReset"));
  if (state.conditional) ZERO_CHECK(state.conditional->reset());
  State::ReleaseIfIdle guard{state};
  if (state.resource) {
    ZERO_CHECK(state.resource->acquire());
    state.acquired=true;
  }
  auto& lists=profile?state.timed:state.plain;
  ZERO_CHECK(ze_check(zeCommandQueueExecuteCommandLists(state.queue->handle,uint32_t(lists.size()),lists.data(),nullptr),
                      "zeCommandQueueExecuteCommandLists"));
  started_=true;
  state.pending=true;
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
  State::ReleaseIfIdle guard{*state_};
  for (;;) {
    auto* conditional=state_->conditional.get();
    if (conditional) ZERO_CHECK(conditional->serve());
    ZERO_CHECK(ze_check(zeCommandQueueSynchronize(state_->execution_queue(),std::numeric_limits<uint64_t>::max()),
                        "zeCommandQueueSynchronize"));
    state_->pending=false;
    state_->group_queue.reset();
    started_=false;
    if (!conditional) break;
    ZERO_ASSIGN(next,conditional->resume());
    if (!next) break;
    // The branch skipped this suffix. Keep the timestamps of earlier launches
    // and the host's hold release, then replay only unexecuted commands.
    auto& lists=profiling_?state_->timed:state_->plain;
    if (next>=lists.size()) return failure("invalid batch continuation",ErrorCode::internal);
    ZERO_CHECK(conditional->reset());
    ZERO_CHECK(ze_check(zeCommandQueueExecuteCommandLists(state_->queue->handle,uint32_t(lists.size()-next),
                                                          lists.data()+next,nullptr),"zeCommandQueueExecuteCommandLists"));
    state_->pending=true;
    started_=true;
  }
  profiled_=profiling_;
  if (DispatchTrace* trace=DispatchTrace::current(); trace && profiled_) {
    const auto measured=timings();
    if (!measured) { profiled_=false; return std::unexpected(measured.error()); }
    const auto& times=*measured;
    std::vector<DispatchInfo> dispatches;
    for (size_t i=0;i<names_.size();++i) dispatches.push_back({names_[i],sections_[i],waits_[i],shapes_[i]});
    std::vector<DispatchCounters> counters(names_.size());
    if (const ZeMetrics* metrics=state_->ctx->metrics())
      for (size_t i=0;i<names_.size();++i) {
        const bool skipped=launch_[i] && !launch_[i][0];
        if (!state_->counted[i] || skipped || !(times.dispatch_ms[i]>0)) continue;
        // Counters that cannot be read are left out; the run itself succeeded.
        if (auto read=metrics->read(state_->counted[i],state_->metric_scratch)) counters[i]=*read;
      }
    trace->add(state_.get(),dispatches,times.dispatch_ms,times.dispatch_weight_bytes,times.dispatch_start_ms,counters);
    trace->note(state_->ctx->metrics_note());
  }
  return {};
}
}

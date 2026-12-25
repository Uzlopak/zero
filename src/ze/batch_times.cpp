#include "ze/batch_state.hpp"
#include <algorithm>
#include <cstring>
#include <limits>

namespace zero {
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
    return ahead<=half ? static_cast<long double>(ahead) : -static_cast<long double>((reference-tick)&mask);
  };
  long double first=0, last=0;
  for (const auto& span : spans)
    if (ran(span)) {
      first=std::min(first,offset(span.first));
      last=std::max(last,offset(span.first)+static_cast<long double>((span.second-span.first)&mask));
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

bool ZeBatch::skipped(size_t i) const {
  return skippable_[i] && zeEventQueryStatus(state_->events[i])==ZE_RESULT_NOT_READY;
}

Result<ZeBatch::Times> ZeBatch::timings() const {
  ZERO_CHECK(usable());
  if (!profiled_) return failure("the last run was not profiled");
  const ZeContext& ctx=*state_->ctx;
  std::vector<std::pair<uint64_t,uint64_t>> spans;
  for (size_t i=0;i<state_->events.size();++i) {
    ze_kernel_timestamp_result_t stamp{};  // empty for a jumped-over dispatch, which signals nothing
    if (!skipped(i))
      ZERO_CHECK(ze_check(zeEventQueryKernelTimestamp(state_->events[i],&stamp),"zeEventQueryKernelTimestamp"));
    spans.emplace_back(stamp.global.kernelStart,stamp.global.kernelEnd);
  }
  Times times=times_from(spans,ctx.timestamp_valid_bits(),ctx.timer_resolution_ns());
  // A zero grid still has a span (its launch), so a skipped dispatch shows in the gate, not the timestamps.
  for (size_t i=0;i<spans.size();++i)
    times.dispatch_weight_bytes.push_back(skipped(i) || (launch_[i] && !launch_[i][0]) ? 0 : weight_bytes_[i]);
  return times;
}
}

namespace zero {
Result<std::vector<DispatchCounters>> ZeBatch::counters() const {
  ZERO_CHECK(usable());
  if (!profiled_) return failure("the last run was not profiled");
  std::vector<DispatchCounters> out(names_.size());
  if (const ZeMetrics* metrics=state_->ctx->metrics())
    for (size_t i=0;i<names_.size();++i) {
      if (!state_->counted[i] || skipped(i) || (launch_[i] && !launch_[i][0])) continue;
      ZERO_ASSIGN(read,metrics->read(state_->counted[i],state_->metric_scratch));
      out[i]=read;
    }
  return out;
}
}

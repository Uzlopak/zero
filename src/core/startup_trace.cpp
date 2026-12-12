#include "core/startup_trace.hpp"
#include <algorithm>
#include <array>
#include <sys/resource.h>

namespace zero {
namespace {
std::pair<uint64_t,uint64_t> faults() {
  rusage value{};
  if (getrusage(RUSAGE_SELF,&value)!=0) return {};
  return {uint64_t(std::max(0L,value.ru_minflt)),uint64_t(std::max(0L,value.ru_majflt))};
}
}
thread_local StartupTrace* StartupTrace::current_=nullptr;
StartupTrace::StartupTrace():previous_(current_) { current_=this; }
StartupTrace::~StartupTrace() { current_=previous_; }

size_t StartupTrace::enter(std::string_view name) {
  const size_t parent=stack_.empty()?StartupEntry::no_parent:stack_.back().entry;
  size_t index=0;
  for (;index<entries_.size();++index)
    if (entries_[index].parent==parent && entries_[index].name==name) break;
  if (index==entries_.size()) entries_.push_back({std::string(name),parent});
  if (entries_[index].calls==UINT64_MAX) invalid_=true;
  else ++entries_[index].calls;
  const auto [minor,major]=faults();
  stack_.push_back({index,Clock::now(),0,minor,major});
  return index;
}
void StartupTrace::leave(size_t index) {
  if (stack_.empty() || stack_.back().entry!=index || index>=entries_.size()) { invalid_=true; return; }
  const auto frame=stack_.back();
  const double elapsed=std::chrono::duration<double,std::milli>(Clock::now()-frame.start).count();
  stack_.pop_back();
  auto& entry=entries_[index];
  entry.inclusive_ms+=elapsed;
  entry.self_ms+=std::max(0.0,elapsed-frame.children_ms);
  entry.max_ms=std::max(entry.max_ms,elapsed);
  const auto [minor,major]=faults();
  entry.minor_faults+=minor>=frame.minor?minor-frame.minor:0;
  entry.major_faults+=major>=frame.major?major-frame.major:0;
  if (!stack_.empty()) stack_.back().children_ms+=elapsed;
}
void StartupTrace::add(size_t index,StartupMetrics metrics) {
  if (index>=entries_.size()) { invalid_=true; return; }
  constexpr std::array fields{
      &StartupMetrics::mapped_bytes,&StartupMetrics::source_bytes,&StartupMetrics::prepared_bytes,
      &StartupMetrics::buffer_bytes,&StartupMetrics::allocated_bytes,&StartupMetrics::allocations,
      &StartupMetrics::files,&StartupMetrics::cache_hits,&StartupMetrics::pipelines,
      &StartupMetrics::read_bytes,&StartupMetrics::preparation_dispatches,&StartupMetrics::preparation_submissions};
  for (auto field:fields) {
    auto& value=entries_[index].metrics.*field;
    if (metrics.*field>UINT64_MAX-value) invalid_=true;
    else value+=metrics.*field;
  }
}
StartupScope::StartupScope(std::string_view name):trace_(StartupTrace::current_) {
  if (trace_) entry_=trace_->enter(name);
}
void StartupScope::finish() {
  if (trace_) { trace_->leave(entry_); trace_=nullptr; }
}
void StartupScope::add(StartupMetrics metrics) {
  if (trace_) trace_->add(entry_,metrics);
}
}

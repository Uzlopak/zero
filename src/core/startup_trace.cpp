#include "core/startup_trace.hpp"
#include "core/dispatch_trace.hpp"
#include <algorithm>
#include <array>
#include <format>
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
  constexpr std::array fields{&StartupMetrics::mapped_bytes,&StartupMetrics::uploaded_bytes,&StartupMetrics::kernels};
  for (auto field:fields) {
    auto& value=entries_[index].metrics.*field;
    if (metrics.*field>UINT64_MAX-value) invalid_=true;
    else value+=metrics.*field;
  }
}
Result<std::string> StartupTrace::table() const {
  if (invalid_ || !stack_.empty()) return failure("startup trace: unfinished or unbalanced phases",ErrorCode::internal);
  std::string out="startup trace\n  total ms   self ms  calls  faults min/maj   mapped MB     GPU MB  kernels  phase\n";
  // A child is entered after its parent, so it has the larger index.
  const auto walk=[&](const auto& self,size_t parent,size_t depth)->void {
    for (size_t i=0;i<entries_.size();++i) {
      const StartupEntry& e=entries_[i];
      if (e.parent!=parent) continue;
      out+=std::format("{:10.1f}{:10.1f}{:7}{:11}/{:<6}{:10.1f}{:11.1f}{:9}{}{}\n",e.inclusive_ms,e.self_ms,e.calls,
          e.minor_faults,e.major_faults,double(e.metrics.mapped_bytes)/1e6,double(e.metrics.uploaded_bytes)/1e6,
          e.metrics.kernels,std::string(2+2*depth,' '),e.name);
      self(self,i,depth+1);
    }
  };
  walk(walk,StartupEntry::no_parent,0);
  return out;
}
Result<std::string> StartupTrace::mermaid() const {
  if (invalid_ || !stack_.empty()) return failure("startup trace: unfinished or unbalanced phases",ErrorCode::internal);
  std::string out="flowchart TD\n", edges;
  for (size_t i=0;i<entries_.size();++i) {
    const StartupEntry& e=entries_[i];
    out+=std::format("  p{}[\"{}<br/>{:.1f} ms, self {:.1f} ms, {} calls<br/>faults {}/{}, mapped {:.1f} MB, GPU {:.1f} MB, {} kernels\"]\n",
        i,mermaid_text(e.name),e.inclusive_ms,e.self_ms,e.calls,e.minor_faults,e.major_faults,
        double(e.metrics.mapped_bytes)/1e6,double(e.metrics.uploaded_bytes)/1e6,e.metrics.kernels);
    if (e.parent!=StartupEntry::no_parent) edges+=std::format("  p{} --> p{}\n",e.parent,i);
  }
  return out+edges;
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

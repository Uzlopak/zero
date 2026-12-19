// Diagnostic only. Compare the same cold prefix in a single resident model.
// Queue waits include device execution. Kernel timestamps come from separate passes.
#include "bench/agent_trace.hpp"
#include "runner/ze.hpp"
#include <chrono>
#include <format>
#include <iostream>

namespace {
using Clock=std::chrono::steady_clock;
double elapsed(Clock::time_point start) {
  return std::chrono::duration<double,std::milli>(Clock::now()-start).count();
}
struct Measurement {
  double submit=0,wait=0;
  unsigned submissions=0,waits=0;
};
thread_local Measurement sample;
}
extern "C" {
extern decltype(zeCommandQueueExecuteCommandLists) __real_zeCommandQueueExecuteCommandLists;
ze_result_t ZE_APICALL __wrap_zeCommandQueueExecuteCommandLists(ze_command_queue_handle_t queue,
    uint32_t count,ze_command_list_handle_t* lists,ze_fence_handle_t fence) {
  const auto start=Clock::now();
  const auto result=__real_zeCommandQueueExecuteCommandLists(queue,count,lists,fence);
  sample.submit+=elapsed(start);
  ++sample.submissions;
  return result;
}
extern decltype(zeCommandQueueSynchronize) __real_zeCommandQueueSynchronize;
ze_result_t ZE_APICALL __wrap_zeCommandQueueSynchronize(ze_command_queue_handle_t queue,uint64_t timeout) {
  const auto start=Clock::now();
  const auto result=__real_zeCommandQueueSynchronize(queue,timeout);
  sample.wait+=elapsed(start);
  ++sample.waits;
  return result;
}
}

namespace {
using namespace zero;
[[nodiscard]] Status measure(int argc,char** argv) {
  if(argc!=4) return failure("usage: qwen4_prefill_width MODEL PLE KERNEL_DIR");
  ZERO_ASSIGN(data,agent::fixture("admission",7280,3));
  ZERO_ASSIGN(trace,agent::parse_trace(data));
  if(trace.size()<3 || trace[2].tokens.size()!=7280) return failure("unexpected admission fixture");
  const auto ids=std::span(trace[2].tokens);
  ZERO_ASSIGN(file,GgufFile::open(argv[1]));
  ZERO_ASSIGN(config,Qwen4Config::create(file));
  ZERO_ASSIGN(engram,Qwen4Engram::open(argv[2],config));
  Qwen4ZeOptions options;
  options.positions=7680;
  options.nvfp4_kv=true;
  options.paged_state=true;
  options.max_expert_cache=0;
  ZERO_ASSIGN(model,Qwen4Ze::create(file,engram,argv[3],options));
  const auto loaded=model->expert_load_metrics();
  if(!loaded || loaded->loaded!=uint64_t(config.layers)*config.experts || loaded->cache_loads ||
     !model->expert_cache_file().empty()) return failure("expected resident experts");
  const auto pass=[&](size_t width,bool profile,bool report)->Status {
    model->reset();
    model->clear_profile();
    model->enable_profile(profile);
    sample={};
    const auto start=Clock::now();
    for(size_t at=0;at<1024;at+=width)
      ZERO_CHECK(model->prefill_only(ids.subspan(at,width),ids.size()-at-width));
    const auto wall=elapsed(start);
    if(model->expert_reads().requests || model->expert_reads().experts) return failure("expert I/O");
    if(!report) return {};
    std::cout<<std::format(R"({{"runtime":{{"max_expert_cache_slots_per_layer":0,"expert_cache_file":null,"profiling":{}}},"width":{},"wall_ms":{},"submit_ms":{},"wait_ms":{},"other_host_ms":{},"submissions":{},"waits":{},"kernels_ms":{{)",
        profile,width,wall,sample.submit,sample.wait,wall-sample.submit-sample.wait,sample.submissions,sample.waits);
    bool comma=false;
    for(const auto& [name,cost]:model->profile()) {
      if(comma) std::cout<<',';
      std::cout<<std::format("\"{}\":{}",name,cost.ms);
      comma=true;
    }
    std::cout<<"}}"<<std::endl;
    return {};
  };
  ZERO_CHECK(pass(1024,false,false));
  ZERO_CHECK(pass(512,false,false));
  for(size_t width:{1024u,512u,512u,1024u}) ZERO_CHECK(pass(width,false,true));
  for(size_t width:{1024u,512u}) ZERO_CHECK(pass(width,true,true));
  return {};
}
}
int main(int argc,char** argv) {
  if(auto result=measure(argc,argv);!result) {
    std::cerr<<result.error().message<<'\n';
    return 1;
  }
}

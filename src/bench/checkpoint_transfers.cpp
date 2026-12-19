// Isolate the same capture, materialization and apply paths used by the server.
#include "bench/agent_inspect.hpp"
#include "runner/ze.hpp"
#include "serve/backend.hpp"
#include <chrono>
#include <cstring>
#include <format>
#include <iostream>

namespace {
using Clock=std::chrono::steady_clock;
struct Counts {
  size_t copies=0,bytes=0,waits=0;
  Clock::time_point first{};
  double record_us=0;
};
thread_local Counts counts;
}

extern "C" {
extern decltype(zeCommandListAppendMemoryCopy) __real_zeCommandListAppendMemoryCopy;
ze_result_t ZE_APICALL __wrap_zeCommandListAppendMemoryCopy(ze_command_list_handle_t list,void* dst,
    const void* src,size_t n,ze_event_handle_t signal,uint32_t count,ze_event_handle_t* events) {
  if(!counts.copies++) counts.first=Clock::now();
  counts.bytes+=n;
  return __real_zeCommandListAppendMemoryCopy(list,dst,src,n,signal,count,events);
}
extern decltype(zeCommandQueueExecuteCommandLists) __real_zeCommandQueueExecuteCommandLists;
ze_result_t ZE_APICALL __wrap_zeCommandQueueExecuteCommandLists(ze_command_queue_handle_t queue,
    uint32_t count,ze_command_list_handle_t* lists,ze_fence_handle_t fence) {
  if(counts.copies) counts.record_us=std::chrono::duration<double,std::micro>(Clock::now()-counts.first).count();
  return __real_zeCommandQueueExecuteCommandLists(queue,count,lists,fence);
}
extern decltype(zeCommandQueueSynchronize) __real_zeCommandQueueSynchronize;
ze_result_t ZE_APICALL __wrap_zeCommandQueueSynchronize(ze_command_queue_handle_t queue,uint64_t timeout) {
  ++counts.waits;
  return __real_zeCommandQueueSynchronize(queue,timeout);
}
}

namespace zero {
Status CacheInspection::benchmark_transfers(uint32_t tokens,uint32_t repetitions) const {
  if(runners.size()!=2 || !tokens || tokens>runners[0]->positions() || !repetitions)
    return failure("expected two slots and nonempty input");
  auto& src=*runners[0];
  auto& peer=*runners[1];
  std::vector<uint32_t> input(tokens);
  for(uint32_t i=0;i<tokens;++i) input[i]=100+i*7%2000;
  ZERO_CHECK(src.prefill_only(input,16));
  ZERO_CHECK(resident());
  std::vector<uint8_t> host;
  const auto compare=[&](Qwen4Ze& runner,const Checkpoint& saved)->Status {
    const auto check=[&](const void* ptr,const HostBytes& block)->Status {
      if(!block.size()) return {};
      host.resize(block.size());
      ZERO_CHECK(runner.context_->copy(host.data(),ptr,block.size()));
      if(std::memcmp(host.data(),block.data(),block.size())) return failure("checkpoint bytes differ");
      return {};
    };
    const auto whole=runner.whole_buffers();
    if(whole.size()!=saved.whole.size() || !runner.fits_state(saved)) return failure("invalid saved state");
    for(size_t i=0;i<whole.size();++i) ZERO_CHECK(check(whole[i].first,saved.whole[i]));
    for(const auto& segment:saved.segments) {
      size_t index=0;
      for(const auto& [name,buffer]:runner.weights_->states()) {
        const auto rows=runner.state_rows(name,buffer->size());
        if(!rows.row) continue;
        const auto range=qwen4_state_range(rows,segment->from,segment->to,buffer->size());
        ZERO_CHECK(check(buffer->data<uint8_t>()+range.offset,segment->rows[index++]));
      }
    }
    return {};
  };
  for(uint32_t i=0;i<=repetitions;++i) {
    ZERO_CHECK(peer.rewind(0));
    // Keep source device state intact, but give each capture a fresh missing KV segment.
    src.live_.clear();
    const auto sample=[&](std::string_view phase,auto operation)->Status {
      counts={};
      const auto begin=Clock::now();
      ZERO_CHECK(operation());
      const double us=std::chrono::duration<double,std::micro>(Clock::now()-begin).count();
      // A synchronous immediate append blocks once per region. Regular lists wait on their queue.
      std::cout<<std::format(R"({{"phase":"{}","sample":{},"us":{},"copies":{},"bytes":{},"waits":{},"record_us":{}}})",
          phase,i,us,counts.copies,counts.bytes,counts.waits?counts.waits:counts.copies,counts.record_us)<<'\n';
      return {};
    };
    std::shared_ptr<const Checkpoint> saved;
    ZERO_CHECK(sample("capture",[&]()->Status {
      ZERO_ASSIGN(entry,src.capture(false));
      saved=std::move(entry);
      return {};
    }));
    ZERO_CHECK(sample("materialize",[&]{return src.materialize(*saved);}));
    if(!saved->materialized()) return failure("insufficient memory for the KV segment");
    ZERO_CHECK(sample("cross",[&]{return peer.apply(*saved);}));
    if(!i || i==repetitions) {
      ZERO_CHECK(compare(src,*saved));
      ZERO_CHECK(compare(peer,*saved));
    }
    ZERO_CHECK(sample("same",[&]{return peer.apply(*saved);}));
    if(!i || i==repetitions) ZERO_CHECK(compare(peer,*saved));
  }
  return resident();
}

static Status run(int argc,char** argv) {
  if(argc!=5) return failure("usage: qwen4_checkpoint_bench MODEL PLE TOKENS REPETITIONS");
  ZERO_ASSIGN(tokens,parse_number<uint32_t>(argv[3],"tokens"));
  ZERO_ASSIGN(reps,parse_number<uint32_t>(argv[4],"repetitions"));
  if(!tokens || tokens>131072 || !reps || reps>10000) return failure("invalid transfer benchmark size");
  serve::BackendOptions options;
  options.parallel=2;options.context=std::max(512u,tokens+16);options.gguf=argv[1];
  options.qwen4={"--ple",argv[2],"-ctk","nvfp4","-ctv","nvfp4","--expert-cache-max-slots","0",
                 "--cache-ram","2048","--ctx-checkpoints","32"};
  ZERO_ASSIGN(engine,serve::load_engine(options));
  ZERO_ASSIGN(inspection,CacheInspection::bind(engine));
  std::cout<<std::format(R"({{"tokens":{},"context":{},"kv":"nvfp4","runtime":{{"max_expert_cache_slots_per_layer":0,"expert_cache_file":null,"profiling":false}}}})",
                         tokens,engine.context)<<std::endl;
  return inspection.benchmark_transfers(tokens,reps);
}
}
int main(int argc,char** argv) {
  const auto result=zero::run(argc,argv);
  if(!result) { std::cerr<<result.error().message<<'\n'; return 1; }
}

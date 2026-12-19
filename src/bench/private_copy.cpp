// One completed parent. Measure each child's restore, first append and reset
// in isolation. Keep all branches live together until the cleanup phase.
#include "bench/agent_inspect.hpp"
#include "runner/ze.hpp"
#include "serve/backend.hpp"

#include <chrono>
#include <cstring>
#include <format>
#include <iostream>

namespace zero {
namespace {
using Clock=std::chrono::steady_clock;
double elapsed(Clock::time_point start) {
  return std::chrono::duration<double,std::micro>(Clock::now()-start).count();
}
struct Sample {
  double restore=0,append=0,cleanup=0;
  size_t copied=0,direct=0;
};
Status check_logits(Qwen4Ze& runner,std::vector<float>& reference) {
  ZERO_ASSIGN(logits,runner.logits());
  if (logits.empty()) return failure("missing branch logits");
  if (reference.empty()) reference.assign(logits.begin(),logits.end());
  else if (reference.size()!=logits.size() || std::memcmp(logits.data(),reference.data(),logits.size_bytes()))
    return failure("branch logits differ from host restore");
  return {};
}
}

Status CacheInspection::benchmark_private_copy(uint32_t tokens,uint32_t repetitions) const {
  if (runners.size()<2 || !tokens || tokens>=runners.front()->positions() || !repetitions)
    return failure("expected a parent, children and a nonempty prefix with append space");
  auto& parent=*runners.front();
  parent.device_kv_copy_=true;
  std::vector<uint32_t> input(tokens);
  for (uint32_t i=0;i<tokens;++i) input[i]=100+i*7%2000;
  ZERO_CHECK(parent.prefill_only(input,1));
  ZERO_CHECK(resident());
  std::vector<std::vector<float>> reference(runners.size());
  std::shared_ptr<const Checkpoint> saved;
  const auto backing=[&] {
    size_t bytes=0;
    for (const auto* runner:runners) for (const auto& item:runner->weights_->paged_)
      bytes+=item.memory->committed();
    return bytes;
  };
  const auto initial=backing();
  size_t whole=0;
  for (const auto* runner:runners) for (const auto& buffer:runner->whole_buffers()) whole+=buffer.second;
  for (uint32_t rep=0;rep<=repetitions;++rep) {
    saved.reset();
    parent.live_.clear();
    const auto start=Clock::now();
    ZERO_ASSIGN(entry,parent.capture(false));
    saved=std::move(entry);
    ZERO_CHECK(parent.materialize(*saved));
    const auto capture=elapsed(start);
    if (!saved->materialized() || saved->tokens!=input) return failure("incomplete parent snapshot");
    for (bool device:{bool(rep%2),!bool(rep%2)}) {
      std::vector<Sample> samples(runners.size());
      for (size_t i=1;i<runners.size();++i) {
        auto& child=*runners[i];
        auto& s=samples[i];
        child.device_kv_copy_=device;
        if (!child.fits_state(*saved)) return failure("incompatible child state");
        const auto restore=Clock::now();
        ZERO_CHECK(child.apply(*saved,&s.copied,&s.direct));
        s.restore=elapsed(restore);
        if (bool(s.direct)!=device || s.copied!=saved->bytes() || child.position()!=tokens)
          return failure("unexpected transfer path, byte count or child position");
        const uint32_t suffix=3000+uint32_t(i);
        const auto append=Clock::now();
        ZERO_CHECK(child.prefill({&suffix,1}));
        s.append=elapsed(append);
        if (!rep || rep==repetitions) ZERO_CHECK(check_logits(child,reference[i]));
      }
      const auto peak=backing();
      for (size_t i=1;i<runners.size();++i) {
        auto& s=samples[i];
        const auto cleanup=Clock::now();
        runners[i]->reset();
        s.cleanup=elapsed(cleanup);
        if (runners[i]->failed_ || runners[i]->position()) return failure("child reset failed");
        std::cout<<std::format(R"({{"sample":{},"child":{},"path":"{}","capture_us":{},"restore_us":{},"append_us":{},"reset_us":{},"copy_bytes":{},"device_bytes":{},"snapshot_bytes":{},"paged_state_bytes":{},"page_growth_bytes":{},"whole_state_bytes":{},"state_and_snapshot_bytes":{}}})",
          rep,i,device?"device":"host",capture,s.restore,s.append,s.cleanup,s.copied,s.direct,
          saved->bytes(),peak,peak-initial,whole,peak+whole+saved->bytes())<<'\n';
      }
    }
  }
  // An append must not modify the captured prefix. Reuse the same suffix
  // on the continuing parent, then force a stale-ticket restore in a child.
  const uint32_t suffix=3001;
  ZERO_CHECK(parent.prefill({&suffix,1}));
  ZERO_CHECK(check_logits(parent,reference[1]));
  parent.reset();
  auto& child=*runners[1];
  child.device_kv_copy_=true;
  size_t direct=0;
  ZERO_CHECK(child.apply(*saved,nullptr,&direct));
  if (direct || !saved->device_rows.expired()) return failure("stale parent device rows survived reset");
  ZERO_CHECK(child.prefill({&suffix,1}));
  ZERO_CHECK(check_logits(child,reference[1]));
  ZERO_CHECK(resident());
  std::cout<<R"({"verified":true,"parent_continued":true,"host_fallback":true})"<<std::endl;
  return {};
}

static Status run(int argc,char** argv) {
  const bool split=argc==7 && std::string_view(argv[6])=="--split";
  const bool rewind=argc==7 && std::string_view(argv[6])=="--rewind";
  if (argc!=6 && !split && !rewind) return failure("usage: qwen4_private_copy_bench MODEL PLE TOKENS CHILDREN REPETITIONS [--split|--rewind]");
  ZERO_ASSIGN(tokens,parse_number<uint32_t>(argv[3],"tokens"));
  ZERO_ASSIGN(children,parse_number<uint32_t>(argv[4],"children"));
  ZERO_ASSIGN(reps,parse_number<uint32_t>(argv[5],"repetitions"));
  if (!tokens || tokens>131072 || (children!=1 && children!=2 && children!=4 && !(split && children==3)) || !reps || reps>10000)
    return failure("invalid prefix length, child count or sample count");
  serve::BackendOptions options;
  options.parallel=children+1;
  options.context=std::max(512u,tokens+16);
  options.gguf=argv[1];
  options.qwen4={"--ple",argv[2],"-ctk","nvfp4","-ctv","nvfp4","--expert-cache-max-slots","0",
                 "--cache-ram","2048","--ctx-checkpoints","32"};
  ZERO_ASSIGN(engine,serve::load_engine(options));
  ZERO_ASSIGN(inspection,CacheInspection::bind(engine));
  if (inspection.runners.size()!=children+1) return failure("changed branch count");
  std::cout<<std::format(R"({{"tokens":{},"children":{},"context":{},"kv":"nvfp4","runtime":{{"max_expert_cache_slots_per_layer":0,"expert_cache_file":null,"profiling":false}}}})",
                         tokens,children,engine.context)<<std::endl;
  if (rewind) return inspection.benchmark_rewind(tokens,reps);
  return split?inspection.benchmark_shared_copy(tokens,reps):inspection.benchmark_private_copy(tokens,reps);
}
}
int main(int argc,char** argv) {
  const auto result=zero::run(argc,argv);
  if (!result) { std::cerr<<result.error().message<<'\n'; return 1; }
}

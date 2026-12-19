#include "bench/agent_inspect.hpp"
#include "runner/ze.hpp"
#include "serve/backend.hpp"
#include <format>
#include <iostream>

namespace zero {
Status CacheInspection::reset_wave(bool share,bool force) const {
  if (runners.size()<2 || !runners.front()->pool_) return failure("expected a checkpoint pool");
  auto& pool=*runners.front()->pool_;
  for (auto* runner:runners) {
    if (runner->failed_ || runner->position() || runner->bound_prefix_ || !runner->live_.empty())
      return failure("incomplete slot reset");
    runner->invalidate_joint();
    runner->combined_={};
    runner->options_.share_kv=share?KvSharing::release_pages:KvSharing::disabled;
    for (auto& item:runner->weights_->paged_) ZERO_CHECK(item.memory->trim(1));
  }
  if (share && force) force_shared_kv();
  while (pool.evict()) {}
  const auto use=pool.usage();
  if (use.realized || use.pending || use.reserved) return failure("previous wave retained storage");
  return resident();
}

static Status waves(int argc,char** argv) {
  const bool force=argc==9 && std::string_view(argv[8])=="--force-shared-kv";
  if (argc!=8 && !force) return failure("usage: qwen4_kv_waves MODEL PLE SLOTS CONTEXT TRACE RAM_MIB PAIRS [--force-shared-kv]");
  ZERO_ASSIGN(slots,parse_number<uint32_t>(argv[3],"slots"));
  ZERO_ASSIGN(context,parse_number<uint32_t>(argv[4],"context"));
  ZERO_ASSIGN(json,agent::read_trace(argv[5]));
  ZERO_ASSIGN(trace,agent::parse_trace(json));
  ZERO_ASSIGN(ram,parse_number<uint32_t>(argv[6],"RAM MiB"));
  ZERO_ASSIGN(pairs,parse_number<uint32_t>(argv[7],"pairs"));
  if (!pairs || pairs>100 || !ram || slots<2 || slots>8 || !context || trace.empty() || !trace.front().messages.empty())
    return failure("invalid paired RAM-only token replay");
  serve::BackendOptions options;
  options.parallel=slots;
  options.context=context;
  options.gguf=argv[1];
  options.qwen4={"--ple",argv[2],"-ctk","nvfp4","-ctv","nvfp4","--expert-cache-max-slots","0",
                 "--cache-ram",std::to_string(ram),"--ctx-checkpoints","32"};
  ZERO_ASSIGN(engine,serve::load_engine(options));
  if (engine.context!=context || engine.sequences.size()+1!=slots) return failure("unexpected slot configuration");
  ZERO_ASSIGN(inspection,CacheInspection::bind(engine));
  engine.cache.share_prefill=true;
  agent::Replay replay(std::move(engine),false);
  const bool rendezvous=trace.size()==slots && std::ranges::all_of(trace,[](const auto& t) {
    return !t.after && !t.parent && !t.arrival_ms && !t.reject && t.messages.empty();
  });
  std::cout<<std::format(R"({{"kind":"runtime","slots":{},"context":{},"kv":"nvfp4","ram_mib":{},"runtime":{{"max_expert_cache_slots_per_layer":0,"expert_cache_file":null,"profiling":false}}}})",
                         slots,context,ram)<<std::endl;
  for (uint32_t pair=0;pair<=pairs;++pair) {
    agent::Rows reference;
    for (bool share:{bool(pair%2),!bool(pair%2)}) {
      ZERO_CHECK(replay.restart_slots());
      ZERO_CHECK(inspection.reset_wave(share,force));
      std::cout<<std::format(R"({{"kind":"wave","pair":{},"shared":{}}})",pair,share)<<std::endl;
      ZERO_ASSIGN(rows,replay.run(trace,false,false,rendezvous));
      ZERO_CHECK(inspection.resident());
      ZERO_CHECK(agent::report(trace,rows,replay.epoch,false));
      ZERO_CHECK(inspection.memory(std::cout));
      std::cout.flush();
      if (reference.empty()) reference=std::move(rows);
      else {
        std::vector<size_t> before,after;
        for (size_t i=0;i<rows.size();++i) {
          if (reference[i].ids!=rows[i].ids || reference[i].finish!=rows[i].finish)
            return failure("paired replay changed output at turn "+std::to_string(i));
          if (rendezvous && reference[i].result.cached_tokens!=rows[i].result.cached_tokens)
            return failure("controlled replay changed producer or cache boundary");
          // Any simultaneous sibling can be the producer.
          before.push_back(reference[i].result.cached_tokens);
          after.push_back(rows[i].result.cached_tokens);
        }
        std::ranges::sort(before);
        std::ranges::sort(after);
        if (before!=after) return failure("paired replay changed cache boundaries");
      }
    }
  }
  return {};
}
}
int main(int argc,char** argv) {
  if (auto result=zero::waves(argc,argv);!result) {std::cerr<<result.error().message<<'\n';return 1;}
}

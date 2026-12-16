// Opt-in real-model oracle. Compare complete logit bit patterns, including the
// exact verify prefix, packed prefill overflow, evictions and a warm reset.
#include "runner/ze.hpp"
#include <bit>
#include <iostream>

namespace {
using namespace zero;
struct Observed {
  std::vector<uint32_t> bits;
  ExpertActivity::Snapshot activity;
};
[[nodiscard]] Result<Observed> collect(const GgufFile& file,const Qwen4Engram& engram,
                                                  const char* dir,uint32_t slots,const char* path) {
  Qwen4ZeOptions options;
  options.positions=160;
  options.max_expert_cache=slots;
  options.expert_activity=true;
  options.model_path=path;
  ZERO_ASSIGN(gpu,Qwen4Ze::create(file,engram,dir,options));
  if (slots) std::cout<<slots<<" slots, startup backing "<<gpu->expert_cache_bytes()<<" bytes"<<std::endl;
  std::vector<uint32_t> input(131),bits;
  for (size_t i=0;i<input.size();++i) input[i]=uint32_t(100+i*31);
  for (unsigned pass=0;pass<2;++pass) {
    gpu->reset();
    gpu->enable_profile(pass==1);
    gpu->clear_profile();
    ZERO_CHECK(gpu->prefill(input));
    if (slots) std::cout<<"after prompt "<<gpu->expert_cache_bytes()<<" bytes"<<std::endl;
    if (pass) {
      for (const auto& [name,cost]:gpu->profile())
        if (name.starts_with("expert_")) std::cout<<"prompt "<<name<<" "<<cost.ms<<" ms\n";
      gpu->clear_profile();
    }
    for (unsigned i=0;i<=8;++i) {
      ZERO_ASSIGN(logits,gpu->logits());
      for (float value:logits) bits.push_back(std::bit_cast<uint32_t>(value));
      ZERO_ASSIGN(token,gpu->selected());
      bits.push_back(uint32_t(token));
      if (i<8) ZERO_CHECK(gpu->forward(uint32_t(token)));
    }
    if (pass) for (const auto& [name,cost]:gpu->profile())
      if (name.starts_with("expert_") || name=="(between dispatches)")
        std::cout<<"decode "<<name<<" "<<cost.ms/8<<" ms/token\n";
  }
  std::cout<<slots<<" slots checked"<<std::endl;
  return Observed{std::move(bits),gpu->expert_activity()->snapshot()};
}
[[nodiscard]] Status run(int argc,char** argv) {
  if (argc!=4) return failure("usage: expert_cache_check MODEL ENGRAM KERNEL_DIR");
  ZERO_ASSIGN(file,GgufFile::open(argv[1]));
  ZERO_ASSIGN(config,Qwen4Config::create(file));
  ZERO_ASSIGN(engram,Qwen4Engram::open(argv[2],config));
  ZERO_ASSIGN(expected,collect(file,engram,argv[3],0,argv[1]));
  for (uint32_t slots:{config.experts_used,config.experts/2}) {
    ZERO_ASSIGN(actual,collect(file,engram,argv[3],slots,argv[1]));
    if (actual.bits!=expected.bits) return failure("resident and streamed logits or selections differ");
    if (actual.activity.prefill.counts!=expected.activity.prefill.counts ||
        actual.activity.decode.counts!=expected.activity.decode.counts)
      return failure("resident and streamed expert activity differs");
  }
  std::cout<<"all logits, selections and expert activity counts identical\n";
  return {};
}
}
int main(int argc,char** argv) {
  const auto status=run(argc,argv);
  if (!status) { std::cerr<<status.error().message<<'\n';return 1; }
}

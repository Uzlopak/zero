// Opt-in real-model oracle. Compare a repeated prefix with a cache hit, then
// compare fixed-seed target picks with and without speculative verification.
#include "runner/ze.hpp"
#include <algorithm>
#include <cstring>
#include <iostream>

namespace {
using namespace zero;
[[nodiscard]] Status check(Qwen4Ze& gpu,double temp,PenaltyParams params) {
  constexpr uint32_t length=10;
  const std::vector<uint32_t> prompt(17,17);
  const auto prefix=std::span(prompt).first(prompt.size()-1);
  gpu.reset();
  ZERO_CHECK(gpu.set_sampling(0,0.9,42));
  ZERO_CHECK(gpu.prefill_only(prefix,1));
  ZERO_CHECK(gpu.checkpoint());
  ZERO_CHECK(gpu.forward(prompt.back()));
  ZERO_ASSIGN(raw,gpu.logits());
  const std::vector<float> unmodified(raw.begin(),raw.end());

  gpu.reset();
  ZERO_CHECK(gpu.set_sampling(temp,0.9,42,params));
  ZERO_CHECK(gpu.prefill_only(prefix,1));
  ZERO_CHECK(gpu.forward(prompt.back()));
  ZERO_ASSIGN(projected,gpu.logits());
  if (projected.size()!=unmodified.size() || std::memcmp(projected.data(),unmodified.data(),projected.size_bytes()))
    return failure("penalties changed the raw projection");
  ZERO_ASSIGN(first,gpu.selected());
  std::vector<uint32_t> expected{uint32_t(first)};
  while (expected.size()<length) {
    ZERO_CHECK(gpu.forward(expected.back()));
    ZERO_ASSIGN(token,gpu.selected());
    expected.push_back(uint32_t(token));
  }

  gpu.reset();
  ZERO_CHECK(gpu.set_sampling(0,1,7,{1.5f,1,0,0}));
  ZERO_CHECK(gpu.forward(5));
  ZERO_ASSIGN(restored,gpu.restore_checkpoint(prompt,0));
  if (restored!=prefix.size()) return failure("penalty oracle missed its checkpoint");
  ZERO_CHECK(gpu.set_sampling(temp,0.9,42,params));
  ZERO_CHECK(gpu.forward(prompt.back()));
  ZERO_ASSIGN(next,gpu.selected());
  std::vector<uint32_t> actual{uint32_t(next)};
  const auto before=gpu.drafted();
  while (actual.size()<length) {
    ZERO_ASSIGN(known,gpu.speculate(actual.back(),length-uint32_t(actual.size())-1));
    actual.insert(actual.end(),known.begin(),known.end());
  }
  if (expected!=actual) return failure("cached speculative tokens differ from fresh scalar decoding");
  if (gpu.drafted()==before) return failure("fixture did not exercise verification");
  std::cout<<"temperature "<<temp<<", "<<gpu.drafted()-before<<" drafts, identical tokens and raw projection"<<std::endl;
  return {};
}
[[nodiscard]] Status run(int argc,char** argv) {
  if (argc<4) return failure("usage: qwen4_penalties_check MODEL ENGRAM KERNEL_DIR [--slots N] [--mtp | --dflash2 DIR]");
  Qwen4ZeOptions options;
  options.model_path=argv[1];
  options.positions=64;
  options.drafts=3;
  options.adaptive=false;
  for (int i=4;i<argc;++i) {
    const std::string_view flag=argv[i];
    if (flag=="--slots" && i+1<argc) {
      ZERO_ASSIGN(n,parse_number<uint32_t>(argv[++i],flag));options.max_expert_cache=n;
    } else if (flag=="--mtp") options.draft=true;
    else if (flag=="--dflash2" && i+1<argc) options.dflash2=argv[++i];
    else return failure("unknown option or missing value");
  }
  const bool lookup=!options.draft && options.dflash2.empty();
  if (lookup) options.ngram=2;
  ZERO_ASSIGN(file,GgufFile::open(argv[1]));
  ZERO_ASSIGN(config,Qwen4Config::create(file));
  ZERO_ASSIGN(engram,Qwen4Engram::open(argv[2],config));
  ZERO_ASSIGN(gpu,Qwen4Ze::create(file,engram,argv[3],options));
  // Reward the repeated ID for the lookup fixture so there is a matching suffix.
  ZERO_CHECK(check(*gpu,0,{1.1f,-1,0.25f,lookup?-2.f:0.1f}));
  ZERO_CHECK(check(*gpu,0.7,{1.2f,16,0.5f,lookup?-2.f:0.2f}));
  return {};
}
}
int main(int argc,char** argv) {
  const auto status=run(argc,argv);
  if (!status) { std::cerr<<status.error().message<<'\n';return 1; }
  return 0;
}

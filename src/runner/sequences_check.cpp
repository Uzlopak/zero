// Opt-in real-model oracle: old eager solo runner versus two paged independent sequences.
#include "runner/ze.hpp"
#include <algorithm>
#include <cstring>
#include <iostream>

using namespace zero;
namespace {
struct Run {
  std::vector<uint32_t> prompt,out;
  std::vector<std::vector<float>> logits;
  size_t fed=0,position=0;
  uint32_t offered=0,accepted=0,offered0=0,accepted0=0;
  double temperature;
  uint64_t seed;
};
Status begin(Qwen4Ze& gpu,Run& run) {
  gpu.reset();run.fed=0;run.out.clear();run.logits.clear();
  run.offered0=gpu.drafted();run.accepted0=gpu.accepted();
  return gpu.set_sampling(run.temperature,0.9,run.seed);
}
Status step(Qwen4Ze& gpu,Run& run,bool draft,uint32_t maximum=UINT32_MAX) {
  if (run.fed<run.prompt.size()) {
    const size_t count=std::min(Qwen4Ze::prefill_piece,run.prompt.size()-1-run.fed);
    if (count) {
      ZERO_CHECK(gpu.prefill(std::span(run.prompt).subspan(run.fed,count),run.prompt.size()-run.fed-count));
      run.fed+=count;return {};
    }
    ZERO_CHECK(gpu.set_sampling(run.temperature,0.9,run.seed));
    ZERO_CHECK(gpu.forward(run.prompt.back()));++run.fed;
  } else if (draft) {
    ZERO_ASSIGN(tokens,gpu.speculate(run.out.back(),maximum));
    run.out.insert(run.out.end(),tokens.begin(),tokens.end());return {};
  } else ZERO_CHECK(gpu.forward(run.out.back()));
  ZERO_ASSIGN(token,gpu.selected());run.out.push_back(uint32_t(token));
  ZERO_ASSIGN(logits,gpu.logits());run.logits.emplace_back(logits.begin(),logits.end());
  return {};
}
void finish(Qwen4Ze& gpu,Run& run) {
  run.position=gpu.position();run.offered=gpu.drafted()-run.offered0;run.accepted=gpu.accepted()-run.accepted0;
}
Status same(const Run& got,const Run& want,bool varying=false) {
  if(varying) {
    if(got.out.size()<32||want.out.size()<32||!std::equal(got.out.begin(),got.out.begin()+32,want.out.begin()))
      return failure("varying draft limits changed the output tokens",ErrorCode::validation);
    if(got.logits.empty()||want.logits.empty()||got.logits.front().size()!=want.logits.front().size()||
        std::memcmp(got.logits.front().data(),want.logits.front().data(),got.logits.front().size()*4))
      return failure("varying draft limits changed prefill logits",ErrorCode::validation);
    return {};
  }
  if(got.out!=want.out) {
    const auto mismatch=std::ranges::mismatch(got.out,want.out);
    return failure("token mismatch at "+std::to_string(mismatch.in1-got.out.begin()),ErrorCode::validation);
  }
  if (got.position!=want.position||got.offered!=want.offered||got.accepted!=want.accepted||got.logits.size()!=want.logits.size())
    return failure("state/count mismatch: position "+std::to_string(got.position)+"/"+std::to_string(want.position)+
        " drafts "+std::to_string(got.offered)+"/"+std::to_string(want.offered)+" accepted "+std::to_string(got.accepted)+"/"+std::to_string(want.accepted),ErrorCode::validation);
  for(size_t i=0;i<got.logits.size();++i)
    if(got.logits[i].size()!=want.logits[i].size()||std::memcmp(got.logits[i].data(),want.logits[i].data(),got.logits[i].size()*4))
      return failure("interleaved logits are not bit-identical",ErrorCode::validation);
  return {};
}
Status interrupted(Qwen4Ze& a) {
  ZERO_ASSIGN(b,a.new_sequence());
  std::vector<uint32_t> prompt(Qwen4Ze::prefill_piece),other(prompt.size());
  for (size_t i=0;i<prompt.size();++i) {
    prompt[i]=uint32_t(50+i*7%2000);
    other[i]=uint32_t(70+i*11%2000);
  }
  a.reset();
  ZERO_CHECK(a.prefill_only(prompt,1));
  const auto original=a.expert_activity()->snapshot().prefill.latest;
  ZERO_CHECK(a.forward(77));
  ZERO_ASSIGN(reference,a.logits());
  const std::vector<float> expected(reference.begin(),reference.end());
  a.reset();
  Status status;
  unsigned calls=0;
  ZERO_ASSIGN(ran,a.prefill_layers(prompt,1,[&] {
    ++calls;
    status=b->prefill_only(other,1);
  }));
  ZERO_CHECK(status);
  if (!ran || calls!=1) return failure("missing prefill interruption",ErrorCode::validation);
  if (a.expert_activity()->snapshot().prefill.latest!=original)
    return failure("sibling overwrote paused expert counts",ErrorCode::validation);
  ZERO_CHECK(a.forward(77));
  ZERO_ASSIGN(actual,a.logits());
  if (actual.size()!=expected.size() || std::memcmp(expected.data(),actual.data(),actual.size_bytes()))
    return failure("sibling overwrote paused prefill state",ErrorCode::validation);
  std::cout<<"interrupted prefill logits bit-identical\n";
  return {};
}
Status check(int argc,char** argv) {
  if(argc<4)return failure("usage: qwen4_sequences_check MODEL PLE KERNEL_DIR [--nvfp4] [--draft|--dflash2 DIR] [--positions N]");
  Qwen4ZeOptions options;options.positions=16384;options.expert_activity=true;
  bool varying=false;
  for(int i=4;i<argc;++i) {
    const std::string_view flag=argv[i];
    if(flag=="--nvfp4")options.nvfp4_kv=true;
    else if(flag=="--vary-drafts")varying=true;
    else if(flag=="--draft") {options.draft=true;options.drafts=3;}
    else if(flag=="--dflash2"&&i+1<argc) {options.dflash2=argv[++i];options.drafts=7;options.adaptive=false;}
    else if(flag=="--positions"&&i+1<argc) {
      ZERO_ASSIGN(n,parse_number<uint32_t>(argv[++i],"--positions"));
      if(n<4096)return failure("--positions must be at least 4096");
      options.positions=n;
    }
    else return failure("unknown option");
  }
  ZERO_ASSIGN(file,GgufFile::open(argv[1]));ZERO_ASSIGN(config,Qwen4Config::create(file));
  ZERO_ASSIGN(engram,Qwen4Engram::open(argv[2],config));
  ZERO_ASSIGN(solo,Qwen4Ze::create(file,engram,argv[3],options));
  ZERO_ASSIGN(b,solo->new_sequence());
  auto* a=solo.get();
  for(double temperature:{0.0,0.7}) {
    Run left{{},{},{},0,0,0,0,0,0,temperature,42},right=left;right.seed=43;
    for(size_t i=0;i<2050;++i)left.prompt.push_back(uint32_t(50+i*7%2000));
    // Cross multiple physical-page boundaries, including after command lists have been recorded.
    for(size_t i=0;i<std::min<size_t>(8194,options.positions-128);++i)right.prompt.push_back(uint32_t(70+i*11%2000));
    auto alone_a=left,alone_b=right;
    for(auto* run:{&alone_a,&alone_b}) {
      ZERO_CHECK(begin(*solo,*run));
      while(run->out.size()<32)ZERO_CHECK(step(*solo,*run,options.draft||!options.dflash2.empty()));
      finish(*solo,*run);
    }
    ZERO_CHECK(begin(*a,left));ZERO_CHECK(begin(*b,right));
    constexpr uint32_t caps[]{7,3,2,1,0,3,0,7};
    size_t left_turn=0,right_turn=0;
    while(left.out.size()<32||right.out.size()<32) {
      const auto limit=[&](size_t& turn,const Run& run) {
        return varying&&run.fed==run.prompt.size()?caps[turn++%std::size(caps)]:UINT32_MAX;
      };
      if(left.out.size()<32)ZERO_CHECK(step(*a,left,options.draft||!options.dflash2.empty(),limit(left_turn,left)));
      if(right.out.size()<32)ZERO_CHECK(step(*b,right,options.draft||!options.dflash2.empty(),limit(right_turn,right)));
    }
    finish(*a,left);finish(*b,right);
    std::cout<<"checking first sequence, temperature "<<temperature<<std::endl;
    ZERO_CHECK(same(left,alone_a,varying));
    std::cout<<"checking second sequence, temperature "<<temperature<<std::endl;
    ZERO_CHECK(same(right,alone_b,varying));
    std::cout<<"temperature "<<temperature<<": both sequences' "<<(varying?"first 32 tokens and prefill logits":"tokens, logits and draft counts")<<" bit-identical\n";
  }
  if (options.nvfp4_kv && !options.draft && options.dflash2.empty()) {
    solo.reset();
    ZERO_CHECK(interrupted(*b));
  }
  return {};
}
}
int main(int argc,char** argv) {
  const auto status=check(argc,argv);if(!status) {std::cerr<<status.error().message<<'\n';return 1;}return 0;
}

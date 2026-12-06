// Runs the Vulkan and Level Zero Qwen3.5 runners on the same tokens: compares logits bit for bit, then
// decodes greedily on both and compares the tokens and speed. usage: qwen35_ze_check MODEL KERNELS DECODE TOKEN...
#include "qwen35_gpu.hpp"
#include "qwen35_ze.hpp"

#include <algorithm>
#include <chrono>
#include <cmath>
#include <cstring>
#include <cstdlib>
#include <iostream>
#include <map>

namespace {
using Clock=std::chrono::steady_clock;
double ms(Clock::time_point since) { return std::chrono::duration<double,std::milli>(Clock::now()-since).count(); }


// Sums GPU time over layers ("blk.N.name" becomes "name") and prints the largest dispatches.
void report(const char* title, const std::unordered_map<std::string,double>& times) {
  std::map<std::string,double> by_kind;
  for (const auto& [name,time]:times) by_kind[name.starts_with("blk.")?name.substr(name.find('.',4)+1):name]+=time;
  std::vector<std::pair<std::string,double>> rows(by_kind.begin(),by_kind.end());
  std::ranges::sort(rows,[](auto& a,auto& b){return a.second>b.second;});
  double total=0; for (auto& r:rows) total+=r.second;
  std::cout<<title<<": GPU time "<<total<<" ms\n";
  for (size_t i=0;i<std::min<size_t>(rows.size(),40);++i) std::cout<<"  "<<rows[i].second<<" ms  "<<rows[i].first<<'\n';
}
zero::Status compare(const char* what, std::span<const float> vk, std::span<const float> ze, uint32_t& bad) {
  size_t differing=0; double worst=0;
  for (size_t i=0;i<vk.size();++i) {
    if (std::memcmp(&vk[i],&ze[i],4)==0) continue;
    ++differing;
    worst=std::max(worst,double(std::fabs(vk[i]-ze[i])));
  }
  std::cout<<what<<": "<<differing<<" of "<<vk.size()<<" logits differ, max |diff| "<<worst<<'\n';
  if (differing) ++bad;
  return {};
}

zero::Status run(int argc, char** argv) {
  if (argc<5) return zero::failure("usage: qwen35_ze_check MODEL KERNELS DECODE TOKEN...");
  ZERO_ASSIGN(file,zero::GgufFile::open(argv[1]));
  ZERO_ASSIGN(decode,zero::parse_number<uint32_t>(argv[3],"decode"));
  std::vector<uint32_t> tokens;
  for (int i=4;i<argc;++i) { ZERO_ASSIGN(token,zero::parse_number<uint32_t>(argv[i],"token")); tokens.push_back(token); }
  const uint32_t positions=uint32_t(tokens.size())+decode+16;
  if (const char* length=std::getenv("ZERO_ZE_DRAFT")) {
    // Drafting on both runners (unscreened on Vulkan, as Level Zero has no screen yet): every step must return the same tokens.
    ZERO_ASSIGN(n,zero::parse_number<uint32_t>(length,"ZERO_ZE_DRAFT"));
    const float p_min=std::getenv("ZERO_ZE_P_MIN")?float(std::atof(std::getenv("ZERO_ZE_P_MIN"))):0.f;
    const uint32_t n_min=std::getenv("ZERO_ZE_N_MIN")?uint32_t(std::atoi(std::getenv("ZERO_ZE_N_MIN"))):0u;
    zero::Qwen35Options options; options.select=true; options.draft=n; options.screen=std::getenv("ZERO_ZE_SCREEN")!=nullptr; options.draft_p_min=p_min; options.draft_min=n_min;
    if (std::getenv("ZERO_ZE_ONLY")) {  // Level Zero alone: its steady drafting speed without Vulkan keeping the GPU busy
      ZERO_ASSIGN(solo,zero::Qwen35Ze::create(file,positions,argv[2],256,{n,n_min,p_min,std::getenv("ZERO_ZE_SCREEN")!=nullptr}));
      ZERO_CHECK(solo->prefill(tokens));
      ZERO_ASSIGN(start,solo->selected());
      uint32_t pending=uint32_t(start), generated=0;
      const auto begin=Clock::now();
      while (generated<decode) { ZERO_ASSIGN(out,solo->speculate(pending)); generated+=uint32_t(out.size()); pending=out.back(); }
      std::cout<<"Level Zero alone: "<<generated<<" tokens, "<<1000.0*generated/ms(begin)<<" tok/s, accepted "<<solo->accepted()<<"/"<<solo->drafted()<<"\n";
      return {};
    }
    ZERO_ASSIGN(vulkan,zero::Qwen35Gpu::create(file,positions,options));
    ZERO_ASSIGN(level_zero,zero::Qwen35Ze::create(file,positions,argv[2],256,{n,n_min,p_min,std::getenv("ZERO_ZE_SCREEN")!=nullptr}));
    if (const char* temperature=std::getenv("ZERO_ZE_TEMP")) {
      const double t=std::atof(temperature);
      ZERO_CHECK(vulkan->set_sampling(t,1.0,1234));
      ZERO_CHECK(level_zero->set_sampling(t,1.0,1234));
    }
    ZERO_CHECK(vulkan->prefill(tokens)); ZERO_CHECK(level_zero->prefill(tokens));
    level_zero->enable_profile(std::getenv("ZERO_ZE_PROFILE_DECODE")!=nullptr);
    ZERO_ASSIGN(first,vulkan->selected());
    ZERO_ASSIGN(ze_first,level_zero->selected());
    if (first!=ze_first) return zero::failure("selected token differs after the prefill");
    uint32_t pending=uint32_t(first), generated=0, steps=0;
    double vk_total=0, ze_total=0;
    while (generated<decode) {
      auto begin=Clock::now();
      ZERO_ASSIGN(a,vulkan->speculate(pending));
      vk_total+=ms(begin);
      begin=Clock::now();
      ZERO_ASSIGN(b,level_zero->speculate(pending));
      ze_total+=ms(begin);
      if (a!=b) {
        std::cout<<"step "<<steps<<": Vulkan";
        for (auto id:a) std::cout<<' '<<id;
        std::cout<<"; Level Zero";
        for (auto id:b) std::cout<<' '<<id;
        std::cout<<'\n';
        return zero::failure("drafted tokens differ");
      }
      generated+=uint32_t(a.size()); ++steps; pending=a.back();
    }
    if (std::getenv("ZERO_ZE_PROFILE_DECODE")) report("Level Zero drafting",level_zero->profile());
    std::cout<<"drafted "<<generated<<" tokens in "<<steps<<" steps: accepted Vulkan "<<vulkan->accepted()<<"/"<<vulkan->drafted()
        <<", Level Zero "<<level_zero->accepted()<<"/"<<level_zero->drafted()<<"; "<<1000.0*generated/vk_total<<" tok/s Vulkan, "
        <<1000.0*generated/ze_total<<" tok/s Level Zero\n";
    return {};
  }
  if (std::getenv("ZERO_ZE_ONLY")) {
    // Level Zero alone (a model too large to hold twice): time a warm prefill and greedy decode, print the tokens.
    ZERO_ASSIGN(level_zero,zero::Qwen35Ze::create(file,positions,argv[2]));
    ZERO_CHECK(level_zero->prefill(tokens)); level_zero->reset();
    auto begin=Clock::now();
    ZERO_CHECK(level_zero->prefill(tokens));
    std::cout<<"prefill "<<tokens.size()<<" tokens: Level Zero "<<ms(begin)<<" ms\n";
    ZERO_ASSIGN(token,level_zero->selected());
    level_zero->enable_profile(std::getenv("ZERO_ZE_PROFILE_DECODE")!=nullptr);
    begin=Clock::now();
    std::cout<<"tokens: "<<token;
    for (uint32_t step=0;step<decode;++step) {
      ZERO_CHECK(level_zero->forward(uint32_t(token)));
      ZERO_ASSIGN(next,level_zero->selected());
      std::cout<<' '<<next; token=next;
    }
    std::cout<<'\n';
    if (std::getenv("ZERO_ZE_PROFILE_DECODE")) report("Level Zero decode",level_zero->profile());
    if (decode) std::cout<<"decode "<<decode<<" tokens: Level Zero "<<1000.0*decode/ms(begin)<<" tok/s\n";
    return {};
  }
  zero::Qwen35Options options; options.select=true;
  const bool exact=std::getenv("ZERO_ZE_EXACT")!=nullptr;  // --exact: FP32 prompt inputs on both runners
  options.int8=!exact;
  ZERO_ASSIGN(vulkan,zero::Qwen35Gpu::create(file,positions,options));
  ZERO_ASSIGN(level_zero,zero::Qwen35Ze::create(file,positions,argv[2],256,{},exact));
  if (const char* temperature=std::getenv("ZERO_ZE_TEMP")) {
    // Both runners draw from the same seeded generator: sampled tokens must match too.
    const double t=std::atof(temperature), p=std::getenv("ZERO_ZE_TOP_P")?std::atof(std::getenv("ZERO_ZE_TOP_P")):1.0;
    ZERO_CHECK(vulkan->set_sampling(t,p,1234));
    ZERO_CHECK(level_zero->set_sampling(t,p,1234));
  }
  uint32_t bad=0;
  // A first run pays for page faults on fresh buffers and cold caches in both runners; time the second.
  if (!std::getenv("ZERO_ZE_COLD")) {
    ZERO_CHECK(vulkan->prefill(tokens)); vulkan->reset();
    ZERO_CHECK(level_zero->prefill(tokens)); level_zero->reset();
  }
  auto begin=Clock::now();
  vulkan->enable_profile(std::getenv("ZERO_ZE_PROFILE")!=nullptr);
  ZERO_ASSIGN(vk_logits,vulkan->prefill(tokens));
  const double vk_prefill=ms(begin);
  vulkan->enable_profile(false);
  if (std::getenv("ZERO_ZE_PROFILE")) {
    std::unordered_map<std::string,double> times;
    for (const auto& e:vulkan->profile().entries) times[e.name]+=e.gpu_ms;
    std::cerr<<"Vulkan profile entries "<<vulkan->profile().entries.size()<<"\n";
    report("Vulkan prefill",times);
  }
  begin=Clock::now();
  level_zero->enable_profile(std::getenv("ZERO_ZE_PROFILE")!=nullptr);
  ZERO_CHECK(level_zero->prefill(tokens));
  level_zero->enable_profile(false);
  if (std::getenv("ZERO_ZE_PROFILE")) { report("Level Zero prefill",level_zero->profile()); level_zero->clear_profile(); }
  const double ze_prefill=ms(begin);
  std::cout<<"prefill "<<tokens.size()<<" tokens: Vulkan "<<vk_prefill<<" ms, Level Zero "<<ze_prefill<<" ms\n";
  ZERO_ASSIGN(ze_logits,level_zero->logits());
  ZERO_CHECK(compare("prefill",vk_logits,ze_logits,bad));
  ZERO_ASSIGN(first,vulkan->selected());
  ZERO_ASSIGN(ze_first,level_zero->selected());
  if (first!=ze_first) { std::cout<<"selected token differs: "<<first<<" vs "<<ze_first<<'\n'; ++bad; }
  double vk_total=0, ze_total=0;
  level_zero->enable_profile(std::getenv("ZERO_ZE_PROFILE_DECODE")!=nullptr);
  int32_t token=first;
  for (uint32_t step=0;step<decode;++step) {
    begin=Clock::now();
    ZERO_ASSIGN(a,vulkan->forward(uint32_t(token)));
    vk_total+=ms(begin);
    begin=Clock::now();
    ZERO_CHECK(level_zero->forward(uint32_t(token)));
    ZERO_ASSIGN(b,level_zero->logits());
    ze_total+=ms(begin);
    uint32_t before=bad;
    ZERO_CHECK(compare("decode",a,b,bad));
    if (bad!=before && bad>3) break;
    ZERO_ASSIGN(next,vulkan->selected());
    ZERO_ASSIGN(ze_next,level_zero->selected());
    if (next!=ze_next) { std::cout<<"step "<<step<<": selected token differs: "<<next<<" vs "<<ze_next<<'\n'; ++bad; break; }
    token=next;
  }
  if (std::getenv("ZERO_ZE_PROFILE_DECODE")) report("Level Zero decode",level_zero->profile());
  if (decode) std::cout<<"decode "<<decode<<" tokens: Vulkan "<<1000.0*decode/vk_total<<" tok/s, Level Zero "<<1000.0*decode/ze_total<<" tok/s\n";
  return bad?zero::failure("Level Zero output differs from Vulkan"):zero::Status{};
}
}

int main(int argc, char** argv) {
  const auto status=run(argc,argv);
  if (!status) { std::cerr<<"qwen35_ze_check: "<<status.error().message<<'\n'; return 1; }
  return 0;
}

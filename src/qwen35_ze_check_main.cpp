// Runs the Vulkan and Level Zero Qwen3.5 runners on the same tokens: compares logits bit for bit, then
// decodes greedily on both and compares the tokens and speed. usage: qwen35_ze_check MODEL KERNELS DECODE TOKEN...
#include "qwen35_gpu.hpp"
#include "qwen35_ze.hpp"

#include <algorithm>
#include <chrono>
#include <cmath>
#include <cstring>
#include <iostream>

namespace {
using Clock=std::chrono::steady_clock;
double ms(Clock::time_point since) { return std::chrono::duration<double,std::milli>(Clock::now()-since).count(); }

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
  zero::Qwen35Options options; options.select=true;
  ZERO_ASSIGN(vulkan,zero::Qwen35Gpu::create(file,positions,options));
  ZERO_ASSIGN(level_zero,zero::Qwen35Ze::create(file,positions,argv[2]));
  uint32_t bad=0;
  auto begin=Clock::now();
  ZERO_ASSIGN(vk_logits,vulkan->prefill(tokens));
  const double vk_prefill=ms(begin);
  begin=Clock::now();
  ZERO_ASSIGN(ze_logits,level_zero->prefill(tokens));
  const double ze_prefill=ms(begin);
  std::cout<<"prefill "<<tokens.size()<<" tokens: Vulkan "<<vk_prefill<<" ms, Level Zero "<<ze_prefill<<" ms\n";
  ZERO_CHECK(compare("prefill",vk_logits,ze_logits,bad));
  ZERO_ASSIGN(first,vulkan->selected());
  ZERO_ASSIGN(ze_first,level_zero->selected());
  if (first!=ze_first) { std::cout<<"selected token differs: "<<first<<" vs "<<ze_first<<'\n'; ++bad; }
  double vk_total=0, ze_total=0;
  int32_t token=first;
  for (uint32_t step=0;step<decode;++step) {
    begin=Clock::now();
    ZERO_ASSIGN(a,vulkan->forward(uint32_t(token)));
    vk_total+=ms(begin);
    begin=Clock::now();
    ZERO_ASSIGN(b,level_zero->forward(uint32_t(token)));
    ze_total+=ms(begin);
    uint32_t before=bad;
    ZERO_CHECK(compare("decode",a,b,bad));
    if (bad!=before && bad>3) break;
    ZERO_ASSIGN(next,vulkan->selected());
    ZERO_ASSIGN(ze_next,level_zero->selected());
    if (next!=ze_next) { std::cout<<"step "<<step<<": selected token differs: "<<next<<" vs "<<ze_next<<'\n'; ++bad; break; }
    token=next;
  }
  if (decode) std::cout<<"decode "<<decode<<" tokens: Vulkan "<<1000.0*decode/vk_total<<" tok/s, Level Zero "<<1000.0*decode/ze_total<<" tok/s\n";
  return bad?zero::failure("Level Zero output differs from Vulkan"):zero::Status{};
}
}

int main(int argc, char** argv) {
  const auto status=run(argc,argv);
  if (!status) { std::cerr<<"qwen35_ze_check: "<<status.error().message<<'\n'; return 1; }
  return 0;
}

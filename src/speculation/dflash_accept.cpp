// Manual study: how many of the DFlash 2 drafter's 7 drafts match what the target would say, per prompt. The target decodes
// `generate` tokens greedily one at a time (exact taps); then the sequence is replayed, and at every position the drafter's path
// is compared with the tokens that followed. The mean accepted prefix gives the tokens one speculative step would yield at each
// verify width W (the anchor plus W - 1 drafts): mean(min(prefix, W - 1)) + 1. Acceptance only: it says nothing about the cost of
// a wider verify.
// usage: qwen4_ze_dflash_accept MODEL ENGRAM KERNEL_DIR DRAFTER_DIR GENERATE PROMPT_FILE...
#include "core/file_read.hpp"
#include "runner/ze.hpp"
#include "text/tokenizer.hpp"

#include <algorithm>
#include <charconv>
#include <fstream>
#include <iomanip>
#include <iostream>

namespace {
using namespace zero;

Result<std::vector<uint32_t>> encode(const GgufFile& file, const char* path) {
  std::ifstream in(path,std::ios::binary);
  if (!in) return failure(std::string("cannot read ")+path);
  ZERO_ASSIGN(text,read_text(in,path));
  if (text.empty()) return failure(std::string("cannot read ")+path);
  ZERO_ASSIGN(tokenizer,Tokenizer::create(file));
  ZERO_ASSIGN(encoded,tokenizer.encode(text));
  return std::vector<uint32_t>(encoded.begin(),encoded.end());
}

Status run(int argc, char** argv) {
  if (argc<7) return failure("usage: qwen4_ze_dflash_accept MODEL ENGRAM KERNEL_DIR DRAFTER_DIR GENERATE PROMPT_FILE...");
  uint32_t generate=0;
  const std::string_view count=argv[5];
  const auto [end,error]=std::from_chars(count.data(),count.data()+count.size(),generate);
  if (error!=std::errc{} || end!=count.data()+count.size() || generate<8) return failure("bad GENERATE");
  ZERO_ASSIGN(file,GgufFile::open(argv[1]));
  ZERO_ASSIGN(config,Qwen4Config::create(file));
  ZERO_ASSIGN(engram,Qwen4Engram::open(argv[2],config));
  Qwen4ZeOptions options;
  options.positions=4096;
  options.dflash2=argv[4];
  ZERO_ASSIGN(gpu,Qwen4Ze::create(file,engram,argv[3],options));
  constexpr uint32_t drafts=7;
  std::vector<double> total(drafts+2,0.0);   // by width 1 .. 8
  uint32_t calls=0;
  for (int p=6;p<argc;++p) {
    ZERO_ASSIGN(prompt,encode(file,argv[p]));
    gpu->reset();
    ZERO_CHECK(gpu->set_sampling(0,1.0,1));
    ZERO_CHECK(gpu->prefill(prompt));
    ZERO_ASSIGN(first,gpu->selected());
    std::vector<uint32_t> tokens{uint32_t(first)};
    while (tokens.size()<generate+drafts) {
      ZERO_CHECK(gpu->forward(tokens.back()));
      ZERO_ASSIGN(next,gpu->selected());
      tokens.push_back(uint32_t(next));
    }
    // Replay: the drafter's context is the prompt and the tokens before the anchor.
    gpu->reset();
    ZERO_CHECK(gpu->prefill(prompt));
    std::vector<double> sum(drafts+2,0.0);
    uint32_t n=0;
    for (uint32_t i=0;i<generate;++i) {
      std::vector<uint32_t> path;
      std::vector<float> confidence;
      ZERO_CHECK(gpu->dflash_path(tokens[i],path,confidence));
      if (path.size()<drafts) return failure("this study needs a drafter block of at least 8");
      uint32_t prefix=0;
      while (prefix<drafts && path[prefix]==tokens[i+1+prefix]) ++prefix;
      for (uint32_t w=1;w<=drafts+1;++w) sum[w]+=std::min(prefix,w-1)+1;
      ++n;
      ZERO_CHECK(gpu->forward(tokens[i]));
    }
    std::cout<<argv[p]<<" ("<<prompt.size()<<" prompt tokens, "<<n<<" positions): tokens per step by verify width";
    for (uint32_t w=2;w<=drafts+1;++w) std::cout<<"  W"<<w<<' '<<std::fixed<<std::setprecision(2)<<sum[w]/n;
    std::cout<<'\n';
    for (uint32_t w=1;w<=drafts+1;++w) total[w]+=sum[w];
    calls+=n;
  }
  std::cout<<"all prompts:";
  for (uint32_t w=2;w<=drafts+1;++w) std::cout<<"  W"<<w<<' '<<std::fixed<<std::setprecision(2)<<total[w]/calls;
  std::cout<<'\n';
  return {};
}
}

int main(int argc, char** argv) {
  const auto status=run(argc,argv);
  if (!status) std::cerr<<"qwen4_ze_dflash_accept: "<<status.error().message<<'\n';
  return status?0:1;
}

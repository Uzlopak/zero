// Build: compile with the flags of the target qwen4_ze_prefill_exact_check (build/CMakeFiles/<target>.dir/flags.make) and link
// with its link.txt, this object in place of its own.
// soak MODEL ENGRAM KERNEL_DIR ROUNDS PROMPT_FILE: the MTP draft path on one prompt, again and again. A round is 48
// speculate() steps (the tokens and, where they can be read, all draft logits), then from the prompt again 16 plain steps with
// a draft() before each. Every round must give the first round's hash, and the old build the same hash as the new one.
#include "core/file_read.hpp"
#include "runner/ze.hpp"
#include "text/tokenizer.hpp"
#include <bit>
#include <cmath>
#include <cstdio>
#include <cstdlib>
#include <fstream>
#include <map>
using namespace zero;
namespace {
struct Hash { uint64_t value=1469598103934665603ull; void add(uint32_t v) { value=(value^v)*1099511628211ull; } };
}
static Status run(char** argv) {
  ZERO_ASSIGN(file,GgufFile::open(argv[1]));
  ZERO_ASSIGN(config,Qwen4Config::create(file));
  ZERO_ASSIGN(engram,Qwen4Engram::open(argv[2],config));
  const int rounds=std::atoi(argv[4]);
  std::ifstream in(argv[5],std::ios::binary);
  if (!in) return failure("cannot read the prompt");
  ZERO_ASSIGN(text,read_text(in,argv[5]));
  ZERO_ASSIGN(tokenizer,Tokenizer::create(file));
  ZERO_ASSIGN(encoded,tokenizer.encode(text));
  const std::vector<uint32_t> prompt(encoded.begin(),encoded.end());
  Qwen4ZeOptions options;
  options.positions=prompt.size()+512; options.nvfp4_kv=true; options.checkpoints.count=0;
  options.draft=true; options.drafts=3;
  ZERO_ASSIGN(gpu,Qwen4Ze::create(file,engram,argv[3],options));
  std::map<uint64_t,int> seen;
  uint64_t first=0;
  for (int r=0;r<rounds;++r) {
    Hash hash;
    size_t known=0, reads=0, kept=0;
    const auto logits=[&]() {
      const auto values=gpu->draft_logits();
      if (!values) return false;
      ++reads;
      for (const float v:*values) { hash.add(std::bit_cast<uint32_t>(v)); if (v!=-INFINITY) ++kept; }
      return true;
    };
    gpu->reset();
    ZERO_CHECK(gpu->set_sampling(0,1,42));
    ZERO_CHECK(gpu->prefill(prompt));
    ZERO_ASSIGN(pending,gpu->selected());
    uint32_t last=uint32_t(pending);
    for (int step=0;step<48;++step) {
      ZERO_ASSIGN(tokens,gpu->speculate(last));
      for (const uint32_t t:tokens) hash.add(t);
      hash.add(uint32_t(tokens.size()));
      known+=tokens.size();
      last=tokens.back();
      (void)logits();
    }
    const size_t speculated=reads;
    gpu->reset();
    ZERO_CHECK(gpu->prefill(prompt));
    ZERO_ASSIGN(start,gpu->selected());
    uint32_t token=uint32_t(start);
    for (int step=0;step<16;++step) {
      ZERO_CHECK(gpu->draft(token));
      if (!logits()) return failure("no draft logits after draft()");
      ZERO_ASSIGN(guess,gpu->draft_token());
      hash.add(uint32_t(guess));
      ZERO_CHECK(gpu->forward(token));
      ZERO_ASSIGN(next,gpu->selected());
      token=uint32_t(next);
      hash.add(token);
    }
    if (!r) first=hash.value;
    const bool fresh=!seen[hash.value]++;
    if (!r || fresh || r%10==9)
      std::printf("round %d %016lx%s: %zu tokens in 48 steps, draft logits read %zu+%zu, %.1f rows kept a read\n",r,
          hash.value,hash.value==first?"":" DIFFERS",known,speculated,reads-speculated,double(kept)/double(reads?reads:1));
    std::fflush(stdout);
  }
  std::printf("%d rounds, prompt of %zu tokens:",rounds,prompt.size());
  for (const auto& [value,count]:seen) std::printf(" %016lx x%d%s",value,count,value==first?" (first)":"");
  std::printf("\n");
  return {};
}
int main(int argc,char** argv) {
  if (argc!=6) return 2;
  const auto s=run(argv);
  if (!s) { std::fprintf(stderr,"%s\n",s.error().message.c_str()); return 1; }
}

// The heads in the real model: many rounds of plain, speculative, sampled, penalised and two-sequence decoding with one model loaded.
// Each plain token must be the highest logit (lowest id on a tie, found on the CPU), every other way of decoding must give the plain
// tokens of the same seed, and each round the tokens of the first. The hash printed must be the same for the kernels before and now.
// Compile like .claude/skills/tune-kernel/repeat.cpp.   soak MODEL ENGRAM KERNEL_DIR ROUNDS TOKENS nvfp4|f32 [DFLASH2_DIR]
#include "runner/ze.hpp"
#include "text/tokenizer.hpp"
#include <algorithm>
#include <chrono>
#include <cstdio>
#include <cstdlib>
#include <map>
#include <string>
using namespace zero;
using Tokens=std::vector<uint32_t>;
static int wrong=0;
static Status run(int argc,char** argv) {
  ZERO_ASSIGN(file,GgufFile::open(argv[1]));
  ZERO_ASSIGN(config,Qwen4Config::create(file));
  ZERO_ASSIGN(engram,Qwen4Engram::open(argv[2],config));
  ZERO_ASSIGN(words,Tokenizer::create(file));
  const int rounds=std::atoi(argv[4]); const size_t count=size_t(std::atoi(argv[5])); const bool dflash=argc>7;
  const std::string texts[]{
    "def quicksort(items):\n    \"\"\"Sort a list with quicksort.\"\"\"\n    if len(items) <= 1:\n        return items\n",
    "The history of the lighthouse begins long before electric light. Sailors along rocky coasts",
    "Q: A train leaves at 9:40 and arrives at 13:05. How long is the journey?\nA: Let us count step by step."};
  std::vector<Tokens> prompts;
  for (const auto& text:texts) { ZERO_ASSIGN(ids,words.encode(text)); prompts.emplace_back(ids.begin(),ids.end()); }
  Qwen4ZeOptions options; options.positions=512; options.nvfp4_kv=std::string(argv[6])=="nvfp4"; options.checkpoints.count=0;
  if (dflash) { options.dflash2=argv[7]; options.drafts=7; } else { options.draft=true; options.drafts=3; }
  ZERO_ASSIGN(gpu,Qwen4Ze::create(file,engram,argv[3],options));
  ZERO_ASSIGN(peer,gpu->new_sequence());
  const auto begin=[&](Qwen4Ze& s,const Tokens& prompt,double heat,PenaltyParams p)->Result<uint32_t> {
    s.reset(); ZERO_CHECK(s.set_sampling(heat,0.95,42,p)); ZERO_CHECK(s.prefill(prompt)); ZERO_ASSIGN(t,s.selected()); return uint32_t(t);
  };
  const auto plain=[&](const Tokens& prompt,double heat,PenaltyParams p)->Result<Tokens> {
    ZERO_ASSIGN(first,begin(*gpu,prompt,heat,p)); Tokens out{first};
    for (;;) {
      if (heat==0 && !p.enabled()) {
        ZERO_ASSIGN(y,gpu->logits()); const auto top=uint32_t(std::ranges::max_element(y)-y.begin());
        if (top!=out.back()) { ++wrong; std::printf("WRONG token %zu: %u, highest logit %u\n",out.size(),out.back(),top); }
      }
      if (out.size()>=count) return out;
      ZERO_CHECK(gpu->forward(out.back())); ZERO_ASSIGN(t,gpu->selected()); out.push_back(uint32_t(t));
    }
  };
  const auto fast=[&](const Tokens& prompt,double heat,PenaltyParams p,uint32_t most)->Result<Tokens> {
    ZERO_ASSIGN(first,begin(*gpu,prompt,heat,p)); Tokens out{first};
    while (out.size()<count) { ZERO_ASSIGN(known,gpu->speculate(out.back(),most)); out.insert(out.end(),known.begin(),known.end()); }
    out.resize(count); return out;
  };
  const auto pair=[&](const Tokens& a,const Tokens& b,double heat,uint32_t most)->Result<std::pair<Tokens,Tokens>> {
    ZERO_ASSIGN(fa,begin(*gpu,a,heat,{})); ZERO_ASSIGN(fb,begin(*peer,b,heat,{})); Tokens x{fa},y{fb};
    while (x.size()<count || y.size()<count) {
      const Qwen4Ze::BatchStep steps[]{{gpu.get(),x.back(),most},{peer.get(),y.back(),most}};
      ZERO_ASSIGN(known,Qwen4Ze::speculate_batch(steps));
      x.insert(x.end(),known.tokens[0].begin(),known.tokens[0].end()); y.insert(y.end(),known.tokens[1].begin(),known.tokens[1].end());
    }
    x.resize(count); y.resize(count); return std::pair{x,y};
  };
  PenaltyParams repeat; repeat.repeat_penalty=1.2f;
  std::map<std::string,Tokens> first; std::map<std::string,std::array<int,2>> tally; uint64_t hash=1469598103934665603ull; size_t tokens=0;
  const auto same=[&](const std::string& what,const Tokens& got,const Tokens& want) {
    auto& t=tally[what]; ++t[0]; tokens+=got.size();
    if (got!=want) { ++t[1]; ++wrong; const auto at=std::ranges::mismatch(got,want).in1-got.begin(); std::printf("WRONG %s at token %td: %u, not %u\n",what.c_str(),at,got[size_t(at)],want[size_t(at)]); }
  };
  const auto start=std::chrono::steady_clock::now();
  for (int r=0;r<rounds;++r) {
    const size_t i=size_t(r)%prompts.size(), j=(i+1)%prompts.size(); const uint32_t most=dflash?7:1+uint32_t(r/3)%3;
    const std::string of=" "+std::to_string(i);
    for (const auto& [name,heat,p]:{std::tuple{"greedy",0.0,PenaltyParams{}},std::tuple{"sampled",0.8,PenaltyParams{}},std::tuple{"penalised",0.0,repeat}}) {
      ZERO_ASSIGN(one,plain(prompts[i],heat,p));
      auto [at,fresh]=first.try_emplace(name+of,one);
      if (fresh) for (uint32_t t:one) hash=(hash^t)*1099511628211ull;
      same(std::string(name)+", plain",one,at->second);
      ZERO_ASSIGN(two,fast(prompts[i],heat,p,most)); same(std::string(name)+", speculative",two,at->second);
    }
    if (r<int(prompts.size())) continue;   // the pair needs both prompts' tokens
    ZERO_ASSIGN(both,pair(prompts[i],prompts[j],0,dflash?3:most));
    same("greedy, two sequences",both.first,first.at("greedy"+of)); same("greedy, two sequences",both.second,first.at("greedy "+std::to_string(j)));
    std::fflush(stdout);
  }
  for (const auto& [what,t]:tally) std::printf("%-26s %5d runs, %d wrong\n",what.c_str(),t[0],t[1]);
  std::printf("%d rounds, %zu tokens, drafts kept %u of %u, hash %016lx, %d wrong, %.0f s\n",rounds,tokens,gpu->accepted(),gpu->drafted(),hash,wrong,
              std::chrono::duration<double>(std::chrono::steady_clock::now()-start).count());
  return {};
}
int main(int argc,char** argv) { if (argc<7) return 2; const auto s=run(argc,argv); if (!s) { std::fprintf(stderr,"%s\n",s.error().message.c_str()); return 1; } return wrong!=0; }

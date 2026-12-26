// Manual check: the GPU drafter's path against Dflash2Reference. The trunk runs on the GPU one token at a time (exact
// taps); the reference drafter ingests the very taps the GPU kept, embeds the anchor and the mask and takes the target's
// Q6_K head from the CPU reference (Qwen4Reference), then dflash2_path walks. Every round the two paths are compared and
// the sequence advances by the target's greedy token.
// usage: qwen4_ze_dflash_check MODEL ENGRAM KERNEL_DIR DRAFTER_DIR ROUNDS TOKEN...
#include "reference/dflash2/reference.hpp"
#include "reference/dflash2/selector.hpp"
#include "reference/reference.hpp"
#include "runner/ze.hpp"

#include <charconv>
#include <iostream>

namespace {
using namespace zero;
Result<uint32_t> number(const char* text) {
  const std::string_view view=text;
  uint32_t value=0;
  const auto [end,error]=std::from_chars(view.data(),view.data()+view.size(),value);
  if (error!=std::errc{} || end!=view.data()+view.size()) return failure("not a number: "+std::string(view));
  return value;
}

Status run(int argc, char** argv) {
  if (argc<7) return failure("usage: qwen4_ze_dflash_check MODEL ENGRAM KERNEL_DIR DRAFTER_DIR ROUNDS TOKEN...");
  ZERO_ASSIGN(rounds,number(argv[5]));
  if (!rounds) return failure("ROUNDS must be at least 1");
  std::vector<uint32_t> prompt;
  for (int i=6;i<argc;++i) { ZERO_ASSIGN(t,number(argv[i])); prompt.push_back(t); }
  ZERO_ASSIGN(file,GgufFile::open(argv[1]));
  ZERO_ASSIGN(config,Qwen4Config::create(file));
  ZERO_ASSIGN(engram,Qwen4Engram::open(argv[2],config));
  Qwen4ZeOptions options;
  options.positions=1024;
  options.dflash2=argv[4];
  ZERO_ASSIGN(gpu,Qwen4Ze::create(file,engram,argv[3],options));
  ZERO_ASSIGN(target,Qwen4Reference::create(file,engram));
  ZERO_ASSIGN(model,Dflash2Model::open(argv[4]));
  ZERO_ASSIGN(weights,model.weights());
  ZERO_ASSIGN(books,model.codebooks());
  ZERO_ASSIGN(drafter,Dflash2Reference::create(std::move(weights)));
  const auto& d=drafter.config();
  for (const uint32_t token:prompt) ZERO_CHECK(gpu->forward(token));
  uint32_t same=0, total=0, ingested=0;
  for (uint32_t round=0;round<rounds;++round) {
    ZERO_ASSIGN(pending,gpu->selected());
    const uint32_t pos=uint32_t(gpu->position());
    for (;ingested<pos;++ingested) {
      std::vector<float> taps;
      ZERO_CHECK(gpu->read_taps(ingested,taps));
      ZERO_CHECK(drafter.ingest(taps,1,ingested));
    }
    ZERO_ASSIGN(anchor,target.token_embedding(uint32_t(pending)));
    ZERO_ASSIGN(mask,target.token_embedding(d.mask_id));
    std::vector<float> block=anchor;
    for (uint32_t r=1;r<d.block;++r) block.insert(block.end(),mask.begin(),mask.end());
    ZERO_ASSIGN(hidden,drafter.forward(block,d.block,pos));
    ZERO_ASSIGN(gates,drafter.gates(std::span(hidden).subspan(d.hidden),d.block-1));
    std::vector<Dflash2Candidate> candidates;
    for (uint32_t r=1;r<d.block;++r) {
      ZERO_ASSIGN(logits,target.head(std::span(hidden).subspan(size_t(r)*d.hidden,d.hidden)));
      ZERO_ASSIGN(best,dflash2_top_k(logits,d.top_k));
      candidates.insert(candidates.end(),best.begin(),best.end());
    }
    ZERO_ASSIGN(want,dflash2_path(candidates,d.block-1,d.top_k,gates,books,uint32_t(pending)));
    std::vector<uint32_t> got;
    std::vector<float> confidence;
    ZERO_CHECK(gpu->dflash_path(uint32_t(pending),got,confidence));
    uint32_t agree=0;
    while (agree<got.size() && got[agree]==want.ids[agree]) ++agree;
    std::cout<<"round "<<round<<" position "<<pos<<": GPU path";
    for (const uint32_t id:got) std::cout<<' '<<id;
    std::cout<<" | reference";
    for (const uint32_t id:want.ids) std::cout<<' '<<id;
    std::cout<<" | agree "<<agree<<" of "<<got.size()<<'\n';
    same+=agree; total+=uint32_t(got.size());
    ZERO_CHECK(gpu->forward(uint32_t(pending)));
  }
  std::cout<<"agreeing prefix: "<<same<<" of "<<total<<" drafted tokens\n";
  return same==total?Status{}:failure("the GPU path differs from the reference");
}
}

int main(int argc, char** argv) {
  const auto status=run(argc,argv);
  if (!status) std::cerr<<"qwen4_ze_dflash_check: "<<status.error().message<<'\n';
  return status?0:1;
}

// Manual check of the DFlash 2 drafter against the Qwen4 CPU reference: the target generates greedily from a
// prompt while its taps (layer l + 1's hyper-connection read) feed the drafter's context; then the drafter
// proposes a block from each generated token and the proposals are compared with the target's own tokens.
// A wrong tap definition shows as near-zero acceptance. Slow: it runs the 35B trunk on the CPU.
#include "reference/dflash2/reference.hpp"
#include "reference/dflash2/selector.hpp"
#include "reference/reference.hpp"

#include <algorithm>
#include <charconv>
#include <iostream>
#include <numeric>
#include <string_view>

namespace {
using namespace zero;

uint32_t argmax(std::span<const float> v) { return uint32_t(std::ranges::max_element(v)-v.begin()); }

zero::Status run(int argc, char** argv) {
  uint32_t generate=16, rounds=4;
  std::vector<uint32_t> prompt;
  for (int i=4;i<argc;++i) {
    const std::string_view text=argv[i];
    uint32_t* target=nullptr;
    if (text=="--generate" || text=="--rounds") { target=text=="--generate"?&generate:&rounds; if (++i>=argc) break; }
    const std::string_view number=target?std::string_view(argv[i]):text;
    uint32_t value=0;
    const auto [end,error]=std::from_chars(number.data(),number.data()+number.size(),value);
    if (error!=std::errc{} || end!=number.data()+number.size()) return failure("not a number: "+std::string(number));
    if (target) *target=value; else prompt.push_back(value);
  }
  if (argc<5 || prompt.empty()) return failure("usage: dflash2_check MODEL ENGRAM DRAFTER_DIR TOKEN... [--generate N] [--rounds R]");
  ZERO_ASSIGN(file,GgufFile::open(argv[1]));
  ZERO_ASSIGN(config,Qwen4Config::create(file));
  ZERO_ASSIGN(engram,Qwen4Engram::open(argv[2],config));
  ZERO_ASSIGN(target,Qwen4Reference::create(file,engram));
  target.keep_attention_inputs();
  ZERO_ASSIGN(model,Dflash2Model::open(argv[3]));
  ZERO_ASSIGN(weights,model.weights());
  ZERO_ASSIGN(books,model.codebooks());
  ZERO_ASSIGN(drafter,Dflash2Reference::create(std::move(weights)));
  const auto& d=drafter.config();
  for (const uint32_t t:d.targets)
    if (t+1>=config.layers) return failure("a tap layer is past the trunk");
  if (d.hidden!=config.hidden || d.vocab!=config.vocab) return failure("the drafter and the trunk disagree about widths");

  // The target generates; every position's taps go into the drafter's context as the trunk produces them.
  std::vector<uint32_t> tokens=prompt;
  uint32_t position=0;
  const auto step=[&](uint32_t token, bool logits) -> Result<uint32_t> {
    ZERO_ASSIGN(out,target.forward(token,logits));
    std::vector<float> taps;
    for (const uint32_t t:d.targets) {
      const auto row=target.attention_input(t+1);
      taps.insert(taps.end(),row.begin(),row.end());
    }
    ZERO_CHECK(drafter.ingest(taps,1,position++));
    return logits?argmax(out):0u;
  };
  uint32_t next=0;
  for (size_t i=0;i<prompt.size();++i) {
    ZERO_ASSIGN(chosen,step(prompt[i],i+1==prompt.size()));
    next=chosen;
    std::cerr<<"prompt position "<<i<<" done\n";
  }
  tokens.push_back(next);   // g0, the first generated token, at position prompt.size()
  for (uint32_t i=1;i<generate+d.block;++i) {
    ZERO_ASSIGN(chosen,step(tokens.back(),true));
    tokens.push_back(chosen);
    std::cerr<<"generated "<<i<<" of "<<generate+d.block-1<<'\n';
  }
  std::cout<<"target:";
  for (size_t i=prompt.size();i<tokens.size();++i) std::cout<<' '<<tokens[i];
  std::cout<<'\n';

  uint32_t accepted=0, plain=0, proposed=0;
  for (uint32_t round=0;round<rounds && round+d.block<generate+d.block;++round) {
    const uint32_t anchor_index=uint32_t(prompt.size())+round, pos=anchor_index;
    ZERO_ASSIGN(anchor,target.token_embedding(tokens[anchor_index]));
    ZERO_ASSIGN(mask,target.token_embedding(d.mask_id));
    std::vector<float> block=anchor;
    for (uint32_t r=1;r<d.block;++r) block.insert(block.end(),mask.begin(),mask.end());
    ZERO_ASSIGN(hidden,drafter.forward(block,d.block,pos));
    ZERO_ASSIGN(gates,drafter.gates(std::span(hidden).subspan(d.hidden),d.block-1));
    std::vector<Dflash2Candidate> candidates;
    std::vector<uint32_t> top1;
    for (uint32_t r=1;r<d.block;++r) {
      ZERO_ASSIGN(logits,target.head(std::span(hidden).subspan(size_t(r)*d.hidden,d.hidden)));
      ZERO_ASSIGN(best,dflash2_top_k(logits,d.top_k));
      top1.push_back(best[0].id);
      candidates.insert(candidates.end(),best.begin(),best.end());
    }
    ZERO_ASSIGN(path,dflash2_path(candidates,d.block-1,d.top_k,gates,books,tokens[anchor_index]));
    uint32_t keep=0, keep_plain=0;
    while (keep<path.ids.size() && path.ids[keep]==tokens[anchor_index+1+keep]) ++keep;
    while (keep_plain<top1.size() && top1[keep_plain]==tokens[anchor_index+1+keep_plain]) ++keep_plain;
    std::cout<<"round "<<round<<": anchor "<<tokens[anchor_index]<<" path";
    for (const uint32_t id:path.ids) std::cout<<' '<<id;
    std::cout<<" | accepted "<<keep<<" (top-1 alone "<<keep_plain<<") of "<<path.ids.size()<<'\n';
    accepted+=keep; plain+=keep_plain; proposed+=uint32_t(path.ids.size());
  }
  std::cout<<"accepted "<<accepted<<" of "<<proposed<<" (top-1 alone "<<plain<<")\n";
  return {};
}
}

int main(int argc, char** argv) {
  const auto status=run(argc,argv);
  if (!status) std::cerr<<"dflash2_check: "<<status.error().message<<'\n';
  return status?0:1;
}

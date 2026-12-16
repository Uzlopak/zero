// Opt-in model validation: identical logits after scalar and chunk-recorded MTP cache preparation.
#include "runner/ze.hpp"
#include "text/tokenizer.hpp"

#include <bit>
#include <iostream>

namespace {
using namespace zero;
[[nodiscard]] Result<std::vector<uint32_t>> inspect(const GgufFile& file,const Qwen4Engram& engram,
    std::string_view directory,std::span<const uint32_t> tokens,uint32_t tile,bool nvfp4,bool joined=false) {
  Qwen4ZeOptions options;
  options.positions=4096; options.qsa=16; options.draft=true; options.drafts=3;
  options.draft_prefill=tile!=0; options.draft_prefill_tile=tile?tile:8; options.nvfp4_kv=nvfp4;
  options.draft_prefill_join=joined;
  ZERO_ASSIGN(gpu,Qwen4Ze::create(file,engram,std::string(directory),options));
  std::vector<uint32_t> bits;
  const auto keep=[&](std::span<const float> values) {
    for(float value:values) bits.push_back(std::bit_cast<uint32_t>(value));
  };
  for(const size_t count:{7u,8u,9u,15u,16u,17u,31u,32u,33u,1023u,1024u,1025u,2048u,2051u}) {
    gpu->reset();
    ZERO_CHECK(gpu->prefill(tokens.first(count)));
    for(unsigned step=0;step<3;++step) {
      ZERO_ASSIGN(logits,gpu->logits()); keep(logits);
      ZERO_ASSIGN(next,gpu->selected()); bits.push_back(uint32_t(next));
      ZERO_CHECK(gpu->draft(uint32_t(next)));
      ZERO_ASSIGN(draft,gpu->draft_logits()); keep(draft);
      ZERO_CHECK(gpu->forward(uint32_t(next)));
    }
    // Exercise cache maintenance without a draft head, then verify the next draft after
    // speculative acceptance has replaced any chained rows with trunk-derived keys.
    if(count==33) {
      ZERO_ASSIGN(pending,gpu->selected());
      ZERO_CHECK(gpu->forward(uint32_t(pending)));
      ZERO_ASSIGN(first,gpu->selected());
      ZERO_ASSIGN(known,gpu->speculate(uint32_t(first)));
      bits.insert(bits.end(),known.begin(),known.end());
      ZERO_CHECK(gpu->draft(known.back()));
      ZERO_ASSIGN(after,gpu->draft_logits()); keep(after);
      ZERO_CHECK(gpu->forward(known.back()));
    }
    // A follow-up prompt after generated tokens exercises the boundary with an already advanced draft.
    ZERO_CHECK(gpu->prefill(tokens.subspan(count,16)));
    ZERO_ASSIGN(next,gpu->selected());
    ZERO_CHECK(gpu->draft(uint32_t(next)));
    ZERO_ASSIGN(draft,gpu->draft_logits()); keep(draft);
    std::cout << "checked " << (nvfp4?"nvfp4":"f32") << " tile=" << tile << " join=" << joined << ' ' << count << std::endl;
  }
  return bits;
}
[[nodiscard]] Status run(int argc,char** argv) {
  if(argc!=4) return failure("usage: mtp_prefill_check MODEL ENGRAM KERNEL_DIR");
  ZERO_ASSIGN(file,GgufFile::open(argv[1]));
  ZERO_ASSIGN(config,Qwen4Config::create(file));
  ZERO_ASSIGN(engram,Qwen4Engram::open(argv[2],config));
  ZERO_ASSIGN(tokenizer,Tokenizer::create(file));
  std::string text;
  for(unsigned i=0;i<500;++i) text+="The GPU keeps the model weights and sequence state in device memory. ";
  ZERO_ASSIGN(encoded,tokenizer.encode(text));
  const std::vector<uint32_t> tokens(encoded.begin(),encoded.end());
  if(tokens.size()<2067) return failure("test text too short");
  for(bool nvfp4:{false,true}) {
    ZERO_ASSIGN(scalar,inspect(file,engram,argv[3],tokens,0,nvfp4));
    for(auto [tile,joined]:{std::pair{8u,false},std::pair{8u,true},std::pair{16u,false}}) {
      ZERO_ASSIGN(chunk,inspect(file,engram,argv[3],tokens,tile,nvfp4,joined));
      if(scalar!=chunk) return failure("MTP cache batching changed model bits",ErrorCode::validation);
    }
  }
  std::cout << "all trunk and draft logits are bit-identical\n";
  return {};
}
}
int main(int argc,char** argv) {
  const auto status=run(argc,argv);
  if(!status) {std::cerr << status.error().message << '\n';return 1;}
}

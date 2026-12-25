// Opt-in model validation: identical logits after scalar and chunk-recorded MTP cache preparation.
#include "runner/ze.hpp"
#include "text/tokenizer.hpp"

#include <array>
#include <bit>
#include <functional>
#include <iostream>

namespace {
using namespace zero;
using Keep=std::function<void(std::span<const float>)>;
// Accepted drafts move the MTP cache several positions at once. The text a pass returns does not depend on that cache, the
// number of drafts it accepts and the next draft's logits do. Both must be the same however the cache is updated.
[[nodiscard]] Status accept_drafts(Qwen4Ze& gpu,std::span<const uint32_t> prompt,std::vector<uint32_t>& bits,const Keep& keep) {
  gpu.reset();
  ZERO_CHECK(gpu.prefill(prompt));
  std::array<uint32_t,4> passes{};  // by accepted drafts
  for(unsigned round=0;round<12;++round) {
    ZERO_ASSIGN(pending,gpu.selected());
    uint32_t last=uint32_t(pending);
    for(unsigned step=0;step<1+round%3;++step) {
      ZERO_ASSIGN(known,gpu.speculate(last,2+round%2));
      if(known.empty() || known.size()>passes.size()) return failure("invalid number of accepted drafts",ErrorCode::validation);
      ++passes[known.size()-1];
      bits.push_back(uint32_t(known.size())); bits.insert(bits.end(),known.begin(),known.end());
      last=known.back();
    }
    ZERO_CHECK(gpu.draft(last));
    ZERO_ASSIGN(draft,gpu.draft_logits()); keep(draft);
    ZERO_CHECK(gpu.forward(last));
  }
  if(!passes[2] || !passes[3]) return failure("no pass accepted 2 or none accepted 3 drafts",ErrorCode::validation);
  return {};
}
[[nodiscard]] Result<std::vector<uint32_t>> inspect(const GgufFile& file,const Qwen4Engram& engram,
    std::string_view directory,std::span<const uint32_t> tokens,bool nvfp4,bool batched) {
  Qwen4ZeOptions options;
  options.positions=4096; options.qsa=16; options.draft=true; options.drafts=3;
  options.draft_prefill=batched; options.nvfp4_kv=nvfp4;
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
    // A follow-up prompt after generated tokens exercises the boundary with an already advanced draft.
    ZERO_CHECK(gpu->prefill(tokens.subspan(count,16)));
    ZERO_ASSIGN(next,gpu->selected());
    ZERO_CHECK(gpu->draft(uint32_t(next)));
    ZERO_ASSIGN(draft,gpu->draft_logits()); keep(draft);
    std::cout << "checked " << (nvfp4?"nvfp4":"f32") << " batched=" << batched << ' ' << count << std::endl;
  }
  // A short and a long cache, both ending inside a block of the sparse attention's index.
  for(const size_t prompt:{33u,1025u}) {
    ZERO_CHECK(accept_drafts(*gpu,tokens.first(prompt),bits,keep));
    std::cout << "checked accepted drafts after " << prompt << std::endl;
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
    ZERO_ASSIGN(scalar,inspect(file,engram,argv[3],tokens,nvfp4,false));
    ZERO_ASSIGN(chunk,inspect(file,engram,argv[3],tokens,nvfp4,true));
    if(scalar!=chunk) return failure("MTP cache batching changed model bits",ErrorCode::validation);
  }
  std::cout << "all trunk and draft logits are bit-identical\n";
  return {};
}
}
int main(int argc,char** argv) {
  const auto status=run(argc,argv);
  if(!status) {std::cerr << status.error().message << '\n';return 1;}
}

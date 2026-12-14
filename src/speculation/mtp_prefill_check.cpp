// Opt-in model validation: identical logits after scalar and chunk-recorded MTP cache preparation.
#include "runner/ze.hpp"
#include "text/tokenizer.hpp"

#include <bit>
#include <iostream>

namespace {
using namespace zero;
uint64_t digest(std::span<const float> values) {
  uint64_t hash=14695981039346656037ull;
  for(float value:values) { hash^=std::bit_cast<uint32_t>(value); hash*=1099511628211ull; }
  return hash;
}
[[nodiscard]] Result<std::vector<uint64_t>> inspect(const GgufFile& file,const Qwen4Engram& engram,
    std::string_view directory,std::span<const uint32_t> tokens,bool batched,bool nvfp4) {
  Qwen4ZeOptions options;
  options.positions=4096; options.qsa=16; options.draft=true; options.drafts=3;
  options.draft_prefill=batched; options.nvfp4_kv=nvfp4;
  ZERO_ASSIGN(gpu,Qwen4Ze::create(file,engram,std::string(directory),options));
  std::vector<uint64_t> hashes;
  for(const size_t count:{7u,8u,9u,15u,16u,17u,1023u,1024u,1025u,2048u,2051u}) {
    gpu->reset();
    ZERO_CHECK(gpu->prefill(tokens.first(count)));
    for(unsigned step=0;step<3;++step) {
      ZERO_ASSIGN(logits,gpu->logits()); hashes.push_back(digest(logits));
      ZERO_ASSIGN(next,gpu->selected()); hashes.push_back(uint64_t(next));
      ZERO_CHECK(gpu->draft(uint32_t(next)));
      ZERO_ASSIGN(draft,gpu->draft_logits()); hashes.push_back(digest(draft));
      ZERO_CHECK(gpu->forward(uint32_t(next)));
    }
    // A follow-up prompt after generated tokens exercises the boundary with an already advanced draft.
    ZERO_CHECK(gpu->prefill(tokens.subspan(count,16)));
    ZERO_ASSIGN(next,gpu->selected());
    ZERO_CHECK(gpu->draft(uint32_t(next)));
    ZERO_ASSIGN(draft,gpu->draft_logits()); hashes.push_back(digest(draft));
    std::cout << "checked " << (nvfp4?"nvfp4":"f32") << ' ' << (batched?"chunk":"scalar") << ' ' << count << '\n';
  }
  return hashes;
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
    ZERO_ASSIGN(scalar,inspect(file,engram,argv[3],tokens,false,nvfp4));
    ZERO_ASSIGN(chunk,inspect(file,engram,argv[3],tokens,true,nvfp4));
    if(scalar!=chunk) return failure("MTP cache batching changed model logits",ErrorCode::validation);
  }
  std::cout << "all trunk and draft logits are bit-identical\n";
  return {};
}
}
int main(int argc,char** argv) {
  const auto status=run(argc,argv);
  if(!status) {std::cerr << status.error().message << '\n';return 1;}
}

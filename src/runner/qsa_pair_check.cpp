// Opt-in model check: exact score tiles must preserve trunk/draft logits and continuation.
#include "runner/ze.hpp"
#include <bit>
#include <iostream>

namespace {
using namespace zero;
[[nodiscard]] Result<std::vector<uint32_t>> inspect(const GgufFile& file,const Qwen4Engram& engram,
    const std::string& directory,std::span<const uint32_t> tokens,bool pair,bool nvfp4) {
  Qwen4ZeOptions options;
  options.positions=16384; options.qsa=16; options.draft=true; options.drafts=3;
  options.qsa_pair=pair; options.nvfp4_kv=nvfp4;
  ZERO_ASSIGN(gpu,Qwen4Ze::create(file,engram,directory,options));
  std::vector<uint32_t> bits;
  const auto keep=[&](std::span<const float> values) {
    for(float value:values) bits.push_back(std::bit_cast<uint32_t>(value));
  };
  for(const size_t count:{129u,1025u,4097u,8193u}) {
    gpu->reset();
    ZERO_CHECK(gpu->prefill(tokens.first(count)));
    for(unsigned step=0;step<3;++step) {
      ZERO_ASSIGN(logits,gpu->logits()); keep(logits);
      ZERO_ASSIGN(next,gpu->selected()); bits.push_back(uint32_t(next));
      ZERO_CHECK(gpu->draft(uint32_t(next)));
      ZERO_ASSIGN(draft,gpu->draft_logits()); keep(draft);
      ZERO_CHECK(gpu->forward(uint32_t(next)));
    }
    ZERO_CHECK(gpu->prefill(tokens.subspan(count,129)));
    ZERO_ASSIGN(logits,gpu->logits()); keep(logits);
    std::cout << "checked " << (nvfp4?"nvfp4":"f32") << ' ' << (pair?"pair":"original")
        << ' ' << count << std::endl;
  }
  return bits;
}
[[nodiscard]] Status run(int argc,char** argv) {
  if(argc!=4) return failure("usage: qsa_pair_check MODEL ENGRAM KERNEL_DIR");
  ZERO_ASSIGN(file,GgufFile::open(argv[1]));
  ZERO_ASSIGN(config,Qwen4Config::create(file));
  ZERO_ASSIGN(engram,Qwen4Engram::open(argv[2],config));
  std::vector<uint32_t> tokens(8322);
  for(size_t i=0;i<tokens.size();++i) tokens[i]=uint32_t(100+i*31%10000);
  if(config.vocab<10100) return failure("model vocabulary too small for fixture");
  for(bool nvfp4:{true,false}) {
    ZERO_ASSIGN(original,inspect(file,engram,argv[3],tokens,false,nvfp4));
    ZERO_ASSIGN(pair,inspect(file,engram,argv[3],tokens,true,nvfp4));
    if(original!=pair) return failure("QSA pair changed model bits",ErrorCode::validation);
  }
  std::cout << "all trunk/draft logits and selected IDs are bit-identical\n";
  return {};
}
}
int main(int argc,char** argv) {
  const auto status=run(argc,argv);
  if(!status) {std::cerr << status.error().message << '\n';return 1;}
}

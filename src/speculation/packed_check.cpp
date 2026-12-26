// Real-model check of speculative commits. After each draft, decode one more
// token to expose any difference in the accepted prefix's recurrent state.
#include "runner/ze.hpp"

#include <algorithm>
#include <cstring>
#include <iostream>

namespace {
using namespace zero;
[[nodiscard]] Status check(int argc,char** argv) {
  if(argc!=4 && argc!=5) return failure("usage: packed_check MODEL ENGRAM KERNEL_DIR [DFLASH2_DIR]");
  ZERO_ASSIGN(file,GgufFile::open(argv[1]));
  ZERO_ASSIGN(config,Qwen4Config::create(file));
  ZERO_ASSIGN(engram,Qwen4Engram::open(argv[2],config));
  Qwen4ZeOptions options;
  options.nvfp4_kv=true;
  options.draft=argc==4;
  if (!options.draft) options.dflash2=argv[4];
  options.positions=160;
  options.adaptive=false;
  options.drafts=options.draft?3:7;
  ZERO_ASSIGN(gpu,Qwen4Ze::create(file,engram,argv[3],options));
  std::vector<uint32_t> ids(32);
  for(unsigned i=0;i<ids.size();++i) ids[i]=100+i*31;
  ZERO_CHECK(gpu->set_sampling(0,1,42));
  ZERO_CHECK(gpu->prefill(ids));
  ZERO_ASSIGN(first,gpu->selected());
  std::vector<uint32_t> sequence{uint32_t(first)};
  std::vector<std::vector<float>> truth;
  constexpr uint32_t count=24;
  for(unsigned i=0;i<count;++i) {
    ZERO_CHECK(gpu->forward(sequence.back()));
    ZERO_ASSIGN(next,gpu->selected());
    sequence.push_back(uint32_t(next));
    ZERO_ASSIGN(row,gpu->logits());
    truth.emplace_back(row.begin(),row.end());
  }
  gpu->reset();
  ZERO_CHECK(gpu->set_sampling(0,1,42));
  ZERO_CHECK(gpu->prefill(ids));
  for (uint32_t i=0;i+1<count;) {
    const auto drafts=std::min(count-i-2,1+i%options.drafts);
    ZERO_ASSIGN(known,gpu->speculate(sequence[i],drafts));
    if (known.empty() || known.size()>drafts+1 ||
        !std::equal(known.begin(),known.end(),sequence.begin()+i+1))
      return failure("speculative token mismatch at "+std::to_string(i));
    i+=uint32_t(known.size());
    ZERO_CHECK(gpu->forward(sequence[i]));
    ZERO_ASSIGN(row,gpu->logits());
    if (row.size()!=truth[i].size() || std::memcmp(row.data(),truth[i].data(),row.size_bytes()))
      return failure("different continuation logits at "+std::to_string(i+1));
    ++i;
  }
  // Without an accepted draft only plain steps were compared.
  if (!gpu->accepted()) return failure("no draft was accepted; nothing was checked",ErrorCode::validation);
  std::cout<<(options.draft?"MTP":"DFlash2")<<" packed continuation logits identical, "<<gpu->accepted()<<" of "
           <<gpu->drafted()<<" drafts accepted\n";
  return {};
}
}

int main(int argc,char** argv) {
  const auto status=check(argc,argv);
  if (!status) std::cerr<<status.error().message<<'\n';
  return status?0:1;
}

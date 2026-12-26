// Opt-in real-model oracle. Compare complete logit bit patterns, including the
// exact verify prefix, packed prefill overflow, evictions and a warm reset, and a
// long prompt whose pieces share their expert reads, sent twice.
#include "runner/ze.hpp"
#include <algorithm>
#include <bit>
#include <iostream>

namespace {
using namespace zero;
struct Observed {
  std::vector<uint32_t> bits;
  ExpertActivity::Snapshot activity;
};
[[nodiscard]] Result<Observed> collect(const GgufFile& file,const Qwen4Engram& engram,
                                                  const char* dir,uint32_t slots,const char* path) {
  Qwen4ZeOptions options;
  options.positions=160;
  options.max_expert_cache=slots;
  options.expert_activity=true;
  options.model_path=path;
  ZERO_ASSIGN(gpu,Qwen4Ze::create(file,engram,dir,options));
  if (slots) std::cout<<slots<<" slots, startup backing "<<gpu->expert_cache_bytes()<<" bytes"<<std::endl;
  std::vector<uint32_t> input(131),bits;
  for (size_t i=0;i<input.size();++i) input[i]=uint32_t(100+i*31);
  for (unsigned pass=0;pass<2;++pass) {
    gpu->reset();
    gpu->enable_profile(pass==1);
    gpu->clear_profile();
    ZERO_CHECK(gpu->prefill(input));
    if (slots) std::cout<<"after prompt "<<gpu->expert_cache_bytes()<<" bytes"<<std::endl;
    if (pass) {
      for (const auto& [name,cost]:gpu->profile())
        if (name.starts_with("expert_")) std::cout<<"prompt "<<name<<" "<<cost.ms<<" ms\n";
      gpu->clear_profile();
    }
    for (unsigned i=0;i<=8;++i) {
      ZERO_ASSIGN(logits,gpu->logits());
      for (float value:logits) bits.push_back(std::bit_cast<uint32_t>(value));
      ZERO_ASSIGN(token,gpu->selected());
      bits.push_back(uint32_t(token));
      if (i<8) ZERO_CHECK(gpu->forward(uint32_t(token)));
    }
    if (pass) for (const auto& [name,cost]:gpu->profile())
      if (name.starts_with("expert_") || name=="(between dispatches)")
        std::cout<<"decode "<<name<<" "<<cost.ms/8<<" ms/token\n";
  }
  std::cout<<slots<<" slots checked"<<std::endl;
  return Observed{std::move(bits),gpu->expert_activity()->snapshot()};
}
// Compare packed NVFP4 across resident and cached expert placement.
[[nodiscard]] Result<std::vector<uint32_t>> nvfp4_rows(const GgufFile& file,const Qwen4Engram& engram,
                                                       const char* dir,uint32_t slots,const char* path) {
  Qwen4ZeOptions options;
  options.nvfp4_kv=true;
  options.expert_activity=true;
  options.positions=512;
  options.paged_state=true;
  options.max_expert_cache=slots;
  options.model_path=path;
  ZERO_ASSIGN(gpu,Qwen4Ze::create(file,engram,dir,options));
  // Fourth TTFT repetition, second prompt. The fourth greedy token used to
  // differ even when the first three selections matched.
  std::vector<uint32_t> input{67},bits;
  for (uint32_t j=0;j<320;++j) input.push_back(100+(j*7)%2000);
  for (const size_t length:{320u,7u}) {
    gpu->reset();
    ZERO_CHECK(gpu->set_sampling(0,0.9,42));
    ZERO_CHECK(gpu->prefill(std::span(input).first(length),1));
    for (unsigned row=0;row<10;++row) {
      ZERO_ASSIGN(logits,gpu->logits());
      if (logits.empty()) return failure("missing NVFP4 logits");
      for (float value:logits) bits.push_back(std::bit_cast<uint32_t>(value));
      ZERO_ASSIGN(token,gpu->selected());
      bits.push_back(uint32_t(token));
      if (row<9) ZERO_CHECK(gpu->forward(row?uint32_t(token):input[length]));
    }
  }
  return bits;
}
// One group of two chunks and one more piece after it, resident against cached.
[[nodiscard]] Result<Observed> long_prompt(const GgufFile& file,const Qwen4Engram& engram,const char* dir,
                                           uint32_t slots,const char* path,bool nvfp4,size_t length) {
  Qwen4ZeOptions options;
  options.nvfp4_kv=nvfp4;
  options.expert_activity=true;
  options.positions=4096;
  options.max_expert_cache=slots;
  options.model_path=path;
  ZERO_ASSIGN(gpu,Qwen4Ze::create(file,engram,dir,options));
  std::vector<uint32_t> input(length),bits;
  for (size_t i=0;i<input.size();++i) input[i]=uint32_t(100+(i*i*7+i*31)%20000);
  // The second time most experts are in their slots, so that some layers miss none and skip the passes for misses.
  for (unsigned pass=0;pass<2;++pass) {
    gpu->reset();
    ZERO_CHECK(gpu->prefill(input));
    if (slots) {
      const auto reads=gpu->expert_reads();
      std::cout<<slots<<" slots, long prompt: "<<reads.experts<<" experts read in "<<reads.requests<<" requests"<<std::endl;
    }
    if (gpu->prompt_piece(input.size())!=2048) return failure("a long prompt did not run two chunks as a group");
    for (unsigned i=0;i<=4;++i) {
      ZERO_ASSIGN(logits,gpu->logits());
      for (float value:logits) bits.push_back(std::bit_cast<uint32_t>(value));
      ZERO_ASSIGN(token,gpu->selected());
      bits.push_back(uint32_t(token));
      if (i<4) ZERO_CHECK(gpu->forward(uint32_t(token)));
    }
  }
  return Observed{std::move(bits),gpu->expert_activity()->snapshot()};
}
[[nodiscard]] Status check_long_prompt(const GgufFile& file,const Qwen4Engram& engram,const Qwen4Config& config,
                                       char** argv,bool nvfp4) {
  // 3,000 tokens leave a last piece that the two modes cut differently, around the 128 tokens from which
  // hc_down_prefill_long runs; 3,109 leave one that is no multiple of 8.
  for (const size_t length:{3000u,3109u}) {
    ZERO_ASSIGN(expected,long_prompt(file,engram,argv[3],0,argv[1],nvfp4,length));
    // Half the experts in slots: layers that hit everything only come with many slots.
    for (uint32_t slots:{config.experts/2,64u,config.experts_used}) {
      ZERO_ASSIGN(actual,long_prompt(file,engram,argv[3],slots,argv[1],nvfp4,length));
      const auto of=" at "+std::to_string(length)+" tokens, "+std::to_string(slots)+" slots";
      if (actual.bits!=expected.bits) return failure("long prompt: resident and streamed logits differ"+of);
      if (actual.activity.prefill.counts!=expected.activity.prefill.counts ||
          actual.activity.decode.counts!=expected.activity.decode.counts)
        return failure("long prompt: resident and streamed expert activity differs"+of);
    }
  }
  std::cout<<"long prompts: logits, selections and expert activity identical\n";
  return {};
}
[[nodiscard]] Status run(int argc,char** argv) {
  if (argc!=4 && !(argc==5 && std::string_view(argv[4])=="--nvfp4"))
    return failure("usage: expert_cache_check MODEL ENGRAM KERNEL_DIR [--nvfp4]");
  ZERO_ASSIGN(file,GgufFile::open(argv[1]));
  ZERO_ASSIGN(config,Qwen4Config::create(file));
  ZERO_ASSIGN(engram,Qwen4Engram::open(argv[2],config));
  if (argc==5) {
    ZERO_ASSIGN(expected,nvfp4_rows(file,engram,argv[3],0,argv[1]));
    const size_t stride=size_t(config.vocab)+1;
    if (expected.size()!=20*stride) return failure("wrong resident NVFP4 logit count");
    for (uint32_t slots:{64u,config.experts_used}) {
      ZERO_ASSIGN(actual,nvfp4_rows(file,engram,argv[3],slots,argv[1]));
      if (actual.size()!=expected.size()) return failure("wrong streamed NVFP4 logit count");
      const auto diff=std::ranges::mismatch(expected,actual);
      if (diff.in1!=expected.end()) {
        const auto at=size_t(diff.in1-expected.begin());
        return failure("NVFP4 mismatch with "+std::to_string(slots)+" slots at row "+
                       std::to_string(at/stride)+", column "+std::to_string(at%stride));
      }
      std::cout<<slots<<" slots: 20 complete NVFP4 logit vectors and selections bit-identical\n";
    }
    return check_long_prompt(file,engram,config,argv,true);
  }
  ZERO_ASSIGN(expected,collect(file,engram,argv[3],0,argv[1]));
  for (uint32_t slots:{config.experts_used,config.experts/2}) {
    ZERO_ASSIGN(actual,collect(file,engram,argv[3],slots,argv[1]));
    if (actual.bits!=expected.bits) return failure("resident and streamed logits or selections differ");
    if (actual.activity.prefill.counts!=expected.activity.prefill.counts ||
        actual.activity.decode.counts!=expected.activity.decode.counts)
      return failure("resident and streamed expert activity differs");
  }
  std::cout<<"all logits, selections and expert activity counts identical\n";
  return check_long_prompt(file,engram,config,argv,false);
}
}
int main(int argc,char** argv) {
  const auto status=run(argc,argv);
  if (!status) { std::cerr<<status.error().message<<'\n';return 1; }
}

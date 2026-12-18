// Fresh image bytes and empty sequence state for every sample. The first
// sample also includes the encoder's first use and initial graph recording.
#include "cli/qwen4_prompt.hpp"
#include "model/vision_fixtures.hpp"
#include "runner/ze.hpp"
#include <array>
#include <chrono>
#include <iostream>

namespace {
using namespace zero;
[[nodiscard]] Status run(int argc,char** argv) {
  if (argc!=6) return failure("usage: vision_inference_bench MODEL PLE MMPROJ KERNELS NEWSPAPER");
  ZERO_ASSIGN(file,GgufFile::open(argv[1]));
  ZERO_ASSIGN(config,Qwen4Config::create(file));
  ZERO_ASSIGN(engram,Qwen4Engram::open(argv[2],config));
  ZERO_ASSIGN(tokenizer,Tokenizer::create(file));
  Qwen4ZeOptions options;
  options.positions=1024;
  options.max_expert_cache=0;
  options.model_path=argv[1];
  ZERO_ASSIGN(projector,Projector::open(argv[3],argv[1],file,config,tokenizer,options.positions));
  ZERO_ASSIGN(gpu,Qwen4Ze::create(file,engram,argv[4],options));
  if (!gpu->expert_cache_file().empty() || gpu->expert_load_metrics()->loaded!=uint64_t(config.layers)*config.experts)
    return failure("the benchmark requires all experts in memory");
  ZERO_ASSIGN(ids,qwen4_prompt(tokenizer,"Describe the details of the image in 200 words.",true,1));
  const std::vector<int32_t> input(ids.begin(),ids.end());
  ZERO_ASSIGN(paper,vision_fixture(argv[5]));
  using Clock=std::chrono::steady_clock;
  const auto ms=[](auto duration){return std::chrono::duration<double,std::milli>(duration).count();};
  std::array<int32_t,40> expected{};
  std::cout<<"sample,prompt_tokens,prepare_ms,upload_ms,prefill_ms,decode_tokens_per_second,total_ms\n";
  for (uint8_t sample=0;sample<7;++sample) {
    ZERO_ASSIGN(image,tagged_jpeg(paper,sample));
    gpu->reset();
    const auto start=Clock::now();
    ZERO_ASSIGN(plan,projector->prepare(input,{&image,1},true));
    const auto prepared=Clock::now();
    const std::vector<uint32_t> tokens(plan.tokens.begin(),plan.tokens.end());
    ZERO_CHECK(gpu->set_vision(plan));
    const auto uploaded=Clock::now();
    ZERO_CHECK(gpu->prefill(tokens));
    const auto prompted=Clock::now();
    std::array<int32_t,40> reply{};
    for (size_t j=0;j<reply.size();++j) {
      if (j) ZERO_CHECK(gpu->forward(uint32_t(reply[j-1])));
      ZERO_ASSIGN(token,gpu->selected());
      reply[j]=token;
    }
    const auto end=Clock::now();
    if (!sample) expected=reply;
    if (reply!=expected || gpu->expert_reads().experts) return failure("inconsistent image benchmark");
    // Prefill selects the first token. Only the subsequent forwards count toward decode.
    const double rate=double(reply.size()-1)*1000/ms(end-prompted);
    std::cout<<unsigned(sample)<<','<<tokens.size()<<','<<ms(prepared-start)<<','<<ms(uploaded-prepared)
             <<','<<ms(prompted-uploaded)<<','<<rate<<','<<ms(end-start)<<std::endl;
  }
  ZERO_ASSIGN(answer,tokenizer.decode(expected));
  std::cerr<<answer<<'\n';
  return {};
}
}
int main(int argc,char** argv) {
  const auto status=run(argc,argv);
  if (!status) std::cerr<<status.error().message<<'\n';
  return status?0:1;
}

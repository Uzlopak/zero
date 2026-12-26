// Fresh image bytes and empty sequence state for every sample. The first
// sample also includes the encoder's first use and initial graph recording.
#include "cli/qwen4_prompt.hpp"
#include "qwen-vl/vision_fixtures.hpp"
#include "runner/ze.hpp"
#include <array>
#include <chrono>
#include <iostream>

namespace {
using namespace zero;
// Vary only metadata so every sample misses the row cache and sees identical pixels.
[[nodiscard]] Result<ImageBytes> fresh_image(const ImageBytes& bytes,uint8_t tag) {
  const std::string_view input(reinterpret_cast<const char*>(bytes.data()),bytes.size());
  if (input.size()<12 || !input.starts_with("RIFF") || input.substr(8,4)!="WEBP") return tagged_jpeg(bytes,tag);
  if (bytes.size()>max_image_bytes-10) return failure("invalid WebP benchmark size");
  uint32_t size=0;
  for (size_t i=0;i<4;++i) size|=uint32_t(bytes[4+i])<<(8*i);
  if (size!=bytes.size()-8) return failure("invalid WebP RIFF length");
  ImageBytes copy;
  copy.reserve(bytes.size()+10);
  copy.insert(copy.end(),bytes.begin(),bytes.end());
  copy.insert(copy.end(),{'J','U','N','K',1,0,0,0,tag,0});
  for (size_t i=0;i<4;++i) copy[4+i]=uint8_t((size+10)>>(8*i));
  return copy;
}

[[nodiscard]] Status run(int argc,char** argv) {
  const bool sparse=argc==8 && std::string_view(argv[7])=="--sparse";
  const bool pair=argc==9 && std::string_view(argv[7])=="--pair";
  if (argc!=6 && !((argc==7 || sparse || pair) && std::string_view(argv[6])=="--nvfp4"))
    return failure("usage: vision_inference_bench MODEL PLE MMPROJ KERNELS JPEG_OR_WEBP [--nvfp4 [--sparse | --pair JPEG_OR_WEBP]]");
  ZERO_ASSIGN(file,GgufFile::open(argv[1]));
  ZERO_ASSIGN(config,Qwen4Config::create(file));
  ZERO_ASSIGN(engram,Qwen4Engram::open(argv[2],config));
  ZERO_ASSIGN(tokenizer,Tokenizer::create(file));
  Qwen4ZeOptions options;
  options.positions=sparse?4096:1024;
  options.nvfp4_kv=argc>=7;
  options.max_expert_cache=0;
  options.model_path=argv[1];
  ZERO_ASSIGN(gpu,Qwen4Ze::create(file,engram,argv[4],options));
  ZERO_ASSIGN(projector,Projector::open_device(argv[3],file,config,tokenizer,options.positions,gpu->vision_context(),argv[4]));
  if (!gpu->expert_cache_file().empty() || gpu->expert_load_metrics()->loaded!=uint64_t(config.layers)*config.experts)
    return failure("the benchmark requires all experts in memory");
  std::cerr<<"{\"runtime\":{\"max_expert_cache_slots_per_layer\":"<<options.max_expert_cache
           <<",\"expert_cache_file\":null,\"kv\":\""<<(options.nvfp4_kv?"nvfp4":"f32")<<"\"}}\n";
  std::string prompt;
  if (sparse) for (unsigned i=0;i<272;++i) prompt+="This page is part of a newspaper archive.\n";
  prompt+=pair?"Compare the two images in 200 words.":"Describe the details of the image in 200 words.";
  ZERO_ASSIGN(ids,qwen4_prompt(tokenizer,prompt,true,pair?2:1));
  const std::vector<int32_t> input(ids.begin(),ids.end());
  ZERO_ASSIGN(paper,vision_fixture(argv[5]));
  ImageBytes second;
  if (pair) {
    ZERO_ASSIGN(other,vision_fixture(argv[8]));
    second=std::move(other);
  }
  using Clock=std::chrono::steady_clock;
  const auto ms=[](auto duration){return std::chrono::duration<double,std::milli>(duration).count();};
  std::array<int32_t,40> expected{};
  std::cout<<"sample,prompt_tokens,prepare_ms,upload_ms,prefill_ms,decode_tokens_per_second,total_ms\n";
  for (uint8_t sample=0;sample<(sparse?4:7);++sample) {
    std::array<ImageBytes,2> images;
    ZERO_ASSIGN(image,fresh_image(paper,sample));
    images[0]=std::move(image);
    if (pair) {
      ZERO_ASSIGN(other,fresh_image(second,uint8_t(sample+128)));
      images[1]=std::move(other);
    }
    gpu->reset();
    const auto start=Clock::now();
    ZERO_ASSIGN(plan,projector->prepare(input,std::span(images).first(pair?2:1),true));
    const auto prepared=Clock::now();
    const std::vector<uint32_t> tokens(plan.tokens.begin(),plan.tokens.end());
    if (tokens.empty() || tokens.size()+expected.size()>options.positions) return failure("benchmark exceeds context");
    if (sparse && !qwen4_qsa_selects_at(uint32_t(tokens.size()-1),config.indexer_top_k/config.pool))
      return failure("benchmark prompt must reach sparse attention");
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
  if (pair) std::cerr<<"tower_runs="<<projector->counters().tower_runs<<'\n';
  std::cerr<<answer<<'\n';
  return {};
}
}
int main(int argc,char** argv) {
  const auto status=run(argc,argv);
  if (!status) std::cerr<<status.error().message<<'\n';
  return status?0:1;
}

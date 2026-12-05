// Compares final-position logits (CPU reference or Vulkan) with llama-debug's.
#include "qwen35_gpu.hpp"
#include "qwen35_reference.hpp"

#include <algorithm>
#include <chrono>
#include <cmath>
#include <fstream>
#include <iostream>
#include <numeric>

namespace {
std::vector<uint32_t> top(std::span<const float> x) {
  std::vector<uint32_t> ids(x.size());
  std::iota(ids.begin(),ids.end(),0u);
  const auto count=std::min<size_t>(10,ids.size());
  std::partial_sort(ids.begin(),ids.begin()+ptrdiff_t(count),ids.end(),[&](uint32_t a,uint32_t b){return x[a]>x[b];});
  ids.resize(count);
  return ids;
}

zero::Status compare(const char* path, std::span<const float> logits) {
  std::vector<float> expected(logits.size());
  std::ifstream input(path,std::ios::binary);
  if (!input.read(reinterpret_cast<char*>(expected.data()),std::streamsize(expected.size()*sizeof(float))))
    return zero::failure("cannot read reference logits",zero::ErrorCode::io);
  double mean_a=0,mean_b=0,ab=0,aa=0,bb=0;
  for (size_t i=0;i<expected.size();++i) { mean_a+=logits[i]; mean_b+=expected[i]; }
  mean_a/=double(expected.size()); mean_b/=double(expected.size());
  for (size_t i=0;i<expected.size();++i) {
    const double a=logits[i]-mean_a,b=expected[i]-mean_b;
    ab+=a*b; aa+=a*a; bb+=b*b;
  }
  std::cout<<"correlation="<<ab/std::sqrt(aa*bb)<<'\n';
  for (const auto& [name,values]:{std::pair{"zero",logits},std::pair{"llama",std::span<const float>(expected)}}) {
    std::cout<<name;
    for (uint32_t id:top(values)) std::cout<<' '<<id<<':'<<values[id];
    std::cout<<'\n';
  }
  return {};
}

zero::Status run(int argc, char** argv) {
  if (argc<5) return zero::failure("usage: qwen35_check cpu|gpu|batch|batch-simd|batch-int8 MODEL REFERENCE.bin TOKEN...");
  const std::string_view backend=argv[1];
  ZERO_ASSIGN(file,zero::GgufFile::open(argv[2]));
  std::vector<uint32_t> tokens;
  for (int i=4;i<argc;++i) {
    ZERO_ASSIGN(token,zero::parse_number<uint32_t>(argv[i],"token"));
    tokens.push_back(token);
  }
  if (backend=="cpu-mtp") {
    // Catch the draft block up over the prompt, as the llama.cpp driver does.
    ZERO_ASSIGN(model,zero::Qwen35Reference::create(file));
    std::vector<float> state(model.config().hidden,0.f);
    std::span<const float> logits;
    for (const uint32_t token:tokens) {
      ZERO_CHECK(model.forward(token,false));
      ZERO_ASSIGN(out,model.draft(token,state));
      logits=out;
      state.assign(model.hidden().begin(),model.hidden().end());
    }
    return compare(argv[3],logits);
  }
  if (backend=="cpu") {
    ZERO_ASSIGN(model,zero::Qwen35Reference::create(file));
    std::span<const float> logits;
    for (size_t i=0;i<tokens.size();++i) {
      ZERO_ASSIGN(out,model.forward(tokens[i],i+1==tokens.size()));
      logits=out;
    }
    return compare(argv[3],logits);
  }
  if (backend=="gpu-mtp" || backend=="gpu-mtp-int8") {
    zero::Qwen35Options drafting;
    drafting.draft=3; drafting.int8=backend=="gpu-mtp-int8";
    if (tokens.size()<2) return zero::failure("draft check needs two tokens");
    ZERO_ASSIGN(model,zero::Qwen35Gpu::create(file,512,drafting));
    ZERO_CHECK(model->prefill(std::span(tokens).first(tokens.size()-1)));
    ZERO_ASSIGN(logits,model->probe_draft(tokens.back()));
    return compare(argv[3],logits);
  }
  if (backend!="gpu" && backend!="batch" && backend!="batch-simd" && backend!="batch-int8") return zero::failure("unknown backend");
  zero::Qwen35Options options;
  options.xmx=backend!="batch-simd";
  options.int8=backend=="batch-int8";
  ZERO_ASSIGN(model,zero::Qwen35Gpu::create(file,uint32_t(std::max<size_t>(tokens.size(),512)),options));
  std::span<const float> logits;
  const auto timed=[&](std::span<const uint32_t> part)->zero::Status {
    const auto begin=std::chrono::steady_clock::now();
    ZERO_ASSIGN(out,model->prefill(part));
    logits=out;
    std::cerr<<part.size()<<" tokens "<<std::chrono::duration<double,std::milli>(std::chrono::steady_clock::now()-begin).count()<<" ms\n";
    return {};
  };
  if (backend=="gpu") {
    for (const auto& token:tokens) ZERO_CHECK(timed({&token,1}));
  } else {
    ZERO_CHECK(timed(tokens));
  }
  ZERO_CHECK(compare(argv[3],logits));
  return {};
}
}

int main(int argc, char** argv) {
  const auto status=run(argc,argv);
  if (!status) { std::cerr<<"qwen35_check: "<<status.error().message<<'\n'; return 1; }
  return 0;
}

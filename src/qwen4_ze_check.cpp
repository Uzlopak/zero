// The Level Zero Qwen4 against the CPU reference on the real model, token by
// token and layer by layer. With --layers only the first layers are loaded.
// With --profile the reference is not run: the GPU time per dispatch name is
// printed, averaged over the tokens after the first.
// With --draft the MTP block drafts before every token after the first, checked against the reference.
// usage: qwen4_ze_check MODEL ENGRAM KERNEL_DIR [--layers N] [--profile] [--batched] [--draft] (TOKEN... | --text FILE...)
#include "qwen4_reference.hpp"
#include "qwen4_ze.hpp"
#include "tokenizer.hpp"

#include <algorithm>
#include <charconv>
#include <chrono>
#include <cmath>
#include <fstream>
#include <iterator>
#include <iomanip>
#include <iostream>

namespace zero {
namespace {
[[nodiscard]] Result<uint32_t> number(std::string_view text) {
  uint32_t value=0;
  const auto [end,error]=std::from_chars(text.data(),text.data()+text.size(),value);
  if (error!=std::errc{} || end!=text.data()+text.size()) return failure("not a number: "+std::string(text));
  return value;
}
// Largest difference relative to the largest reference magnitude.
[[nodiscard]] Result<double> difference(std::span<const float> got, std::span<const float> want) {
  if (got.size()<want.size() || want.empty()) return failure("size mismatch");
  double largest=0, scale=0;
  for (size_t i=0;i<want.size();++i) {
    if (!std::isfinite(got[i])) return failure("a GPU value is not finite");
    largest=std::max(largest,std::abs(double(got[i])-want[i]));
    scale=std::max(scale,std::abs(double(want[i])));
  }
  return scale>0?largest/scale:largest;
}
// With `draft` the MTP block drafts each token before the trunk takes it; its rows start with "draft ".
[[nodiscard]] Status report(Qwen4Ze& gpu, std::span<const uint32_t> tokens, bool batched, bool draft) {
  if (tokens.size()<2) return failure("--profile needs at least two tokens");
  // Batched: the whole prompt as chunks (its last token goes alone); otherwise one token at a time.
  if (batched) { ZERO_CHECK(gpu.prefill(tokens)); gpu.reset(); }
  else ZERO_CHECK(gpu.forward(tokens[0]));  // warms the GPU up
  gpu.enable_profile(true);
  const auto start=std::chrono::steady_clock::now();
  if (batched) ZERO_CHECK(gpu.prefill(tokens));
  else for (const uint32_t token:tokens.subspan(1)) {
    if (draft) ZERO_CHECK(gpu.draft(token));
    ZERO_CHECK(gpu.forward(token));
  }
  const double count=double(tokens.size()-(batched?0:1));
  const double wall=std::chrono::duration<double,std::milli>(std::chrono::steady_clock::now()-start).count()/count;
  std::vector<std::pair<double,std::string>> rows;
  double sum=0, drafting=0;
  for (const auto& [name,ms]:gpu.profile()) {
    rows.emplace_back(ms/count,name);
    sum+=ms/count;
    if (name.starts_with("draft ")) drafting+=ms/count;
  }
  std::ranges::sort(rows,std::greater<>());
  std::cout<<std::fixed<<std::setprecision(2);
  for (const auto& [ms,name]:rows) std::cout<<std::setw(8)<<ms<<" ms "<<std::setw(5)<<100*ms/sum<<"%  "<<name<<'\n';
  if (draft) std::cout<<"draft "<<drafting<<" ms of the GPU time\n";
  std::cout<<"GPU "<<sum<<" ms, wall "<<wall<<" ms per token\n";
  return {};
}
// Logits after the prompt, batched against one token at a time: how far the approximation drifts.
struct Drift { double kl=0; bool same_top=false; };
[[nodiscard]] Result<Drift> drift(Qwen4Ze& gpu, std::span<const uint32_t> tokens) {
  const auto run=[&](bool batched, std::vector<float>& out)->Status {
    gpu.reset();
    gpu.set_batched(batched);
    ZERO_CHECK(gpu.prefill(tokens));
    ZERO_ASSIGN(logits,gpu.logits());
    out.assign(logits.begin(),logits.end());
    return {};
  };
  std::vector<float> exact, batched;
  ZERO_CHECK(run(false,exact));
  ZERO_CHECK(run(true,batched));
  const auto log_softmax=[](std::span<const float> v) {
    const double top=*std::ranges::max_element(v);
    double sum=0;
    for (float x:v) sum+=std::exp(x-top);
    std::vector<double> out(v.size());
    for (size_t i=0;i<v.size();++i) out[i]=v[i]-top-std::log(sum);
    return out;
  };
  const auto p=log_softmax(exact), q=log_softmax(batched);
  double kl=0;
  for (size_t i=0;i<p.size();++i) kl+=std::exp(p[i])*(p[i]-q[i]);
  const auto best=[](const std::vector<float>& v) { return std::ranges::max_element(v)-v.begin(); };
  ZERO_ASSIGN(error,difference(batched,exact));
  std::cout<<tokens.size()<<" tokens: KL "<<kl<<" nats, largest relative logit difference "<<error
           <<"; top token exact "<<best(exact)<<", batched "<<best(batched)<<'\n';
  return Drift{kl,best(exact)==best(batched)};
}
// The drift after prefixes of a text, each one token past a whole number of chunks.
[[nodiscard]] Status survey(Qwen4Ze& gpu, const GgufFile& file, const char* path) {
  std::ifstream in(path,std::ios::binary);
  const std::string text{std::istreambuf_iterator<char>(in),{}};
  if (!in || text.empty()) return failure(std::string("cannot read ")+path);
  ZERO_ASSIGN(tokenizer,Tokenizer::create(file));
  ZERO_ASSIGN(encoded,tokenizer.encode(text));
  const std::vector<uint32_t> ids(encoded.begin(),encoded.end());
  double total=0, worst=0;
  int cuts=0, same=0;
  for (const size_t length:{33,65,97,129,193,257,321,385}) {
    if (length>ids.size() || length>gpu.positions()) break;
    ZERO_ASSIGN(one,drift(gpu,std::span(ids).first(length)));
    total+=one.kl;
    worst=std::max(worst,one.kl);
    same+=one.same_top;
    ++cuts;
  }
  if (!cuts) return failure("the text is shorter than 33 tokens");
  std::cout<<path<<": mean KL "<<total/cuts<<", worst "<<worst<<", same top token "<<same<<" of "<<cuts<<'\n';
  return {};
}
[[nodiscard]] Status check(int argc, char** argv) {
  Qwen4ZeOptions options;
  options.trace=true;
  bool profile=false, batched=false, draft=false;
  std::vector<const char*> texts;
  std::vector<uint32_t> tokens;
  for (int i=4;i<argc;++i) {
    if (std::string_view(argv[i])=="--layers" && i+1<argc) {
      ZERO_ASSIGN(layers,number(argv[++i]));
      options.layers=layers;
      continue;
    }
    if (std::string_view(argv[i])=="--profile") { profile=true; options.trace=false; continue; }
    if (std::string_view(argv[i])=="--batched") { batched=true; options.trace=false; continue; }
    if (std::string_view(argv[i])=="--draft") { draft=true; options.draft=true; continue; }
    if (std::string_view(argv[i])=="--text" && i+1<argc) { texts.push_back(argv[++i]); options.trace=false; continue; }
    ZERO_ASSIGN(token,number(argv[i]));
    tokens.push_back(token);
  }
  if (tokens.empty() && texts.empty()) return failure("no tokens");
  ZERO_ASSIGN(file,GgufFile::open(argv[1]));
  ZERO_ASSIGN(config,Qwen4Config::create(file));
  ZERO_ASSIGN(engram,Qwen4Engram::open(argv[2],config));
  // Load the GPU first: its memory check should see the reference's pages as free.
  ZERO_ASSIGN(gpu,Qwen4Ze::create(file,engram,argv[3],options));
  if (profile) return report(*gpu,tokens,batched,draft);
  if (!texts.empty()) {
    for (const char* path:texts) ZERO_CHECK(survey(*gpu,file,path));
    return {};
  }
  if (batched) { ZERO_CHECK(drift(*gpu,tokens)); return {}; }
  ZERO_ASSIGN(reference,Qwen4Reference::create(file,engram));
  const uint32_t layers=options.layers?options.layers:config.layers;
  const bool head=layers==config.layers;
  double worst=0;
  if (draft && !head) return failure("--draft needs every layer");
  for (size_t t=0;t<tokens.size();++t) {
    // The MTP block pairs token t with the residual after position t - 1, before forward(t) replaces it.
    if (draft && t) {
      ZERO_CHECK(gpu->draft(tokens[t]));
      ZERO_ASSIGN(got,gpu->draft_logits());
      ZERO_ASSIGN(guess,gpu->drafted());
      ZERO_ASSIGN(want,reference.draft(tokens[t],reference.residual(layers-1)));
      ZERO_ASSIGN(error,difference(got,want));
      const auto best=std::ranges::max_element(want)-want.begin();
      worst=std::max(worst,error);
      std::cout<<"draft "<<t<<" ("<<tokens[t]<<"): logits "<<std::scientific<<std::setprecision(2)<<error
               <<"; greedy gpu "<<guess<<", reference "<<best<<'\n';
      if (guess!=best) return failure("draft tokens differ");
    }
    const auto start=std::chrono::steady_clock::now();
    ZERO_CHECK(gpu->forward(tokens[t]));
    const double ms=std::chrono::duration<double,std::milli>(std::chrono::steady_clock::now()-start).count();
    ZERO_ASSIGN(want,reference.forward(tokens[t],head));
    std::cout<<"token "<<t<<" ("<<tokens[t]<<"): gpu "<<std::fixed<<std::setprecision(1)<<ms<<" ms with readback\n"
             <<std::scientific<<std::setprecision(2);
    for (uint32_t i=0;i<layers;++i) {
      ZERO_ASSIGN(got,gpu->residual(i));
      ZERO_ASSIGN(error,difference(got,reference.residual(i)));
      worst=std::max(worst,error);
      std::cout<<"  layer "<<i<<(config.recurrent[i]?" gdn  ":" attn ")<<error<<'\n';
    }
    if (!head) continue;
    ZERO_ASSIGN(got,gpu->logits());
    ZERO_ASSIGN(error,difference(got,want));
    ZERO_ASSIGN(chosen,gpu->selected());
    const auto best=std::ranges::max_element(want)-want.begin();
    worst=std::max(worst,error);
    std::cout<<"  logits "<<error<<"; greedy gpu "<<chosen<<", reference "<<best<<'\n';
    if (chosen!=best) return failure("greedy tokens differ");
  }
  std::cout<<"largest relative difference "<<worst<<'\n';
  if (worst>1e-2) return failure("the GPU and the reference disagree");
  return {};
}
}
}
int main(int argc, char** argv) {
  if (argc<5) { std::cerr<<"usage: qwen4_ze_check MODEL ENGRAM KERNEL_DIR [--layers N] TOKEN...\n"; return 2; }
  const auto status=zero::check(argc,argv);
  if (status) return 0;
  std::cerr<<"qwen4_ze_check: "<<status.error().message<<'\n';
  return 1;
}

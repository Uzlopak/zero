// The Qwen4 CPU reference over a text twice, with the FP32 KV cache and with the NVFP4 one (kv_nvfp4.hpp):
// at every position, the KL divergence KL(FP32 || NVFP4) of the next-token distributions and whether their top
// tokens agree; then each run's perplexity on the text's own next tokens (KL measures the difference, perplexity
// which predicts the text better). The first run's log-probabilities are kept (a vocabulary of floats per position).
// usage: qwen4_kv_kl MODEL ENGRAM TEXT [--tokens N]
#include "core/file_read.hpp"
#include "format/gguf.hpp"
#include "model/config.hpp"
#include "model/engram.hpp"
#include "reference/reference.hpp"
#include "text/tokenizer.hpp"

#include <algorithm>
#include <charconv>
#include <cmath>
#include <fstream>
#include <iostream>
#include <string_view>
#include <vector>

namespace {
std::vector<float> log_softmax(std::span<const float> logits) {
  const double top=*std::ranges::max_element(logits);
  double sum=0;
  for (const float x:logits) sum+=std::exp(double(x)-top);
  const double shift=top+std::log(sum);
  std::vector<float> out(logits.size());
  for (size_t i=0;i<logits.size();++i) out[i]=float(double(logits[i])-shift);
  return out;
}
size_t best(std::span<const float> v) { return size_t(std::ranges::max_element(v)-v.begin()); }

zero::Status run(int argc, char** argv) {
  using namespace zero;
  size_t limit=SIZE_MAX;
  if (argc==6 && std::string_view(argv[4])=="--tokens") {
    const std::string_view count=argv[5];
    const auto [end,error]=std::from_chars(count.data(),count.data()+count.size(),limit);
    if (error!=std::errc{} || end!=count.data()+count.size() || !limit) return failure("not a token count");
  } else if (argc!=4) {
    return failure("usage: qwen4_kv_kl MODEL ENGRAM TEXT [--tokens N]");
  }
  ZERO_ASSIGN(file,GgufFile::open(argv[1]));
  ZERO_ASSIGN(config,Qwen4Config::create(file));
  ZERO_ASSIGN(engram,Qwen4Engram::open(argv[2],config));
  ZERO_ASSIGN(model,Qwen4Reference::create(file,engram));
  std::ifstream in(argv[3],std::ios::binary);
  if (!in) return failure(std::string("cannot read ")+argv[3]);
  ZERO_ASSIGN(text,read_text(in,argv[3]));
  if (text.empty()) return failure(std::string("cannot read ")+argv[3]);
  ZERO_ASSIGN(tokenizer,Tokenizer::create(file));
  ZERO_ASSIGN(encoded,tokenizer.encode(text));
  const std::vector<uint32_t> ids(encoded.begin(),encoded.begin()+ptrdiff_t(std::min(limit,encoded.size())));
  if (ids.size()<2) return failure("the text needs at least two tokens");
  std::vector<std::vector<float>> plain;
  for (const uint32_t id:ids) {
    ZERO_ASSIGN(logits,model.forward(id));
    plain.push_back(log_softmax(logits));
  }
  model.reset();
  ZERO_CHECK(model.store_nvfp4());
  double total=0, worst=0, plain_nll=0, nvfp4_nll=0;
  size_t worst_at=0, same=0;
  for (size_t i=0;i<ids.size();++i) {
    ZERO_ASSIGN(logits,model.forward(ids[i]));
    const auto q=log_softmax(logits);
    const auto& p=plain[i];
    double kl=0;
    for (size_t j=0;j<p.size();++j) kl+=std::exp(double(p[j]))*(double(p[j])-q[j]);
    total+=kl;
    if (kl>worst) { worst=kl; worst_at=i; }
    same+=best(p)==best(q);
    if (i+1<ids.size()) { plain_nll-=p[ids[i+1]]; nvfp4_nll-=q[ids[i+1]]; }
    if (i%16==15 || i+1==ids.size()) std::cout<<"position "<<i<<": KL "<<kl<<'\n';
  }
  std::cout<<ids.size()<<" positions: mean KL "<<total/double(ids.size())<<" nats, worst "<<worst<<" at position "
           <<worst_at<<", same top token "<<same<<" of "<<ids.size()<<'\n';
  const double scored=double(ids.size()-1);
  std::cout<<"perplexity: FP32 cache "<<std::exp(plain_nll/scored)<<", NVFP4 cache "<<std::exp(nvfp4_nll/scored)<<'\n';
  return {};
}
}  // namespace

int main(int argc, char** argv) {
  const auto status=run(argc,argv);
  if (!status) std::cerr<<"qwen4_kv_kl: "<<status.error().message<<'\n';
  return status?0:1;
}

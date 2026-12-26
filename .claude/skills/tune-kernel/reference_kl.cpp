// Build: like repeat.cpp, with libqwen4_reference.a and libreference_ops.a in front of the engine's libraries.
// reference_kl ref|gpu MODEL ENGRAM KERNEL_DIR OUT TOKENS TEXT...: distance of every GPU path from the FP32 CPU reference, a point every eight tokens.
// "ref" reads the texts on the CPU, with the FP32 and the NVFP4 cache, and keeps the logits in OUT; "gpu" compares the engine with them.
#include "reference/reference.hpp"
#include "runner/ze.hpp"
#include "text/tokenizer.hpp"
#include <algorithm>
#include <cmath>
#include <cstdio>
#include <cstdlib>
#include <cstring>
#include <fstream>
#include <iterator>
#include <string>
using namespace zero;
using Points=std::vector<std::vector<float>>;
static std::vector<double> soft(const std::vector<float>& v) { const double top=*std::ranges::max_element(v); double sum=0; for (float x:v) sum+=std::exp(x-top);
  std::vector<double> o(v.size()); for (size_t i=0;i<v.size();++i) o[i]=v[i]-top-std::log(sum); return o; }
static std::vector<double> compare(const char* name,const Points& a,const Points& b) { std::vector<double> kls; size_t same=0; double rms=0; size_t count=0;
  for (size_t n=0;n<a.size();++n) { const auto p=soft(a[n]),q=soft(b[n]); double kl=0; for (size_t i=0;i<p.size();++i) { kl+=std::exp(p[i])*(p[i]-q[i]); const double d=double(a[n][i])-b[n][i]; rms+=d*d; ++count; }
    kls.push_back(kl); same+=std::ranges::max_element(p)-p.begin()==std::ranges::max_element(q)-q.begin(); }
  double sum=0; for (double k:kls) sum+=k; auto sorted=kls; std::ranges::sort(sorted);
  std::printf("  %-46s mean KL %.2e, median %.2e, worst %.2e, same top %zu of %zu, logit rms %.4f\n",name,sum/double(kls.size()),sorted[sorted.size()/2],sorted.back(),same,kls.size(),std::sqrt(rms/double(count))); std::fflush(stdout); return kls; }
// Some kernels run only in longer pieces (hc_down_prefill_long from 128 tokens), which eight tokens at a time never reaches: here each point from
// 128 tokens on is the last token of a prompt given in one call. The KL of each point is printed, to pair two builds point by point.
static constexpr uint32_t kOneCall=128;
static void one_call(const Points& ref,const Points& step,const Points& whole) { const size_t first=kOneCall/8-1; const Points r(ref.begin()+first,ref.end()),s(step.begin()+first,step.end());
  const auto kls=compare("reference (same cache) -> prompt in one call",r,whole); compare("generating -> prompt in one call",s,whole);
  size_t equal=0; for (size_t n=0;n<whole.size();++n) equal+=!std::memcmp(s[n].data(),whole[n].data(),whole[n].size()*4);
  std::printf("  the bits of generating at %zu of %zu points\n  KL by point:",equal,whole.size()); for (double k:kls) std::printf(" %.3e",k); std::printf("\n"); std::fflush(stdout); }
static Status run(int argc,char** v) {
  if (argc<8) return failure("usage: reference_kl ref|gpu MODEL ENGRAM KERNEL_DIR OUT TOKENS TEXT..."); const uint32_t length=uint32_t(std::atoi(v[6]))/8*8;
  ZERO_ASSIGN(file,GgufFile::open(v[2])); ZERO_ASSIGN(config,Qwen4Config::create(file)); ZERO_ASSIGN(engram,Qwen4Engram::open(v[3],config)); ZERO_ASSIGN(tokenizer,Tokenizer::create(file));
  std::vector<std::vector<uint32_t>> texts; for (int i=7;i<argc;++i) { std::ifstream in(v[i],std::ios::binary); std::string s((std::istreambuf_iterator<char>(in)),{}); ZERO_ASSIGN(e,tokenizer.encode(s)); if (e.size()<length) return failure("text too short"); texts.emplace_back(e.begin(),e.begin()+length); }
  if (!std::strcmp(v[1],"ref")) { std::ofstream out(v[5],std::ios::binary);
    for (int nv=0;nv<2;++nv) { ZERO_ASSIGN(model,Qwen4Reference::create(file,engram)); if (nv) ZERO_CHECK(model.store_nvfp4());
      for (const auto& ids:texts) { model.reset(); for (uint32_t n=0;n<length;++n) { ZERO_ASSIGN(l,model.forward(ids[n],n%8==7)); if (n%8==7) out.write(reinterpret_cast<const char*>(l.data()),std::streamsize(l.size_bytes())); if (n%64==63) std::fprintf(stderr,"cache %d, %u tokens\n",nv,n+1); } } }
    out.close(); if (!out) return failure("cannot write the reference"); return {}; }
  std::ifstream in(v[5],std::ios::binary); std::vector<Points> ref[2]; for (auto& r:ref) for (size_t t=0;t<texts.size();++t) { Points p(length/8,std::vector<float>(config.vocab)); for (auto& x:p) if (!in.read(reinterpret_cast<char*>(x.data()),std::streamsize(x.size()*4))) return failure("reference file too short"); r.push_back(std::move(p)); }
  for (size_t t=0;t<texts.size();++t) { std::printf("%s, reference:\n",v[7+t]); compare("FP32 cache -> NVFP4 cache",ref[0][t],ref[1][t]); }
  for (int nv=0;nv<2;++nv) { Qwen4ZeOptions o; o.positions=4096; o.nvfp4_kv=nv; o.checkpoints.count=0; ZERO_ASSIGN(gpu,Qwen4Ze::create(file,engram,v[4],o));
    for (size_t t=0;t<texts.size();++t) { Points step,batch,whole; const auto keep=[&](Points& to)->Status { ZERO_ASSIGN(l,gpu->logits()); to.emplace_back(l.begin(),l.end()); return {}; };
      for (uint32_t n=kOneCall;n<=length;n+=8) { gpu->reset(); gpu->set_batched(true); ZERO_CHECK(gpu->prefill(std::span(texts[t]).first(n))); ZERO_CHECK(keep(whole)); }
      gpu->reset(); gpu->set_batched(true); for (uint32_t n=0;n<length;n+=8) { ZERO_CHECK(gpu->prefill(std::span(texts[t]).subspan(n,8))); ZERO_CHECK(keep(batch)); }
      gpu->reset(); gpu->set_batched(true); for (uint32_t n=0;n<length;++n) { ZERO_CHECK(gpu->forward(texts[t][n])); if (n%8==7) ZERO_CHECK(keep(step)); }
      std::printf("%s, GPU with %s cache:\n",v[7+t],nv?"NVFP4":"FP32"); compare("reference (same cache) -> generating",ref[nv][t],step); compare("reference (same cache) -> prompt",ref[nv][t],batch); compare("generating -> prompt",step,batch); if (!whole.empty()) one_call(ref[nv][t],step,whole); if (nv) { compare("reference with FP32 cache -> generating",ref[0][t],step); compare("reference with FP32 cache -> prompt",ref[0][t],batch); } } }
  return {};
}
int main(int c,char** v) { const auto s=run(c,v); if (!s) { std::fprintf(stderr,"%s\n",s.error().message.c_str()); return 1; } }

// ngram_draft against a plain reference: the most recent earlier position whose n tokens equal the sequence's last n,
// the tokens after it (at most the limit, never past the pending token) and the matched length (at most 64).
#include "qwen4/ze/qwen4_ze_kernel.hpp"
#include "qwen4/ze/qwen4_ze_test_support.hpp"
#include "ze/ze_batch.hpp"

#include <random>

using namespace zero;
namespace {
struct Draft { uint32_t count=0, matched=0; std::vector<uint32_t> ids; };
Draft reference(const std::vector<uint32_t>& h, uint32_t n, uint32_t limit) {
  Draft d;
  const size_t length=h.size();
  if (n<1 || length<n+1) return d;
  for (size_t p=length-2;p+1>=n;--p) {
    bool same=true;
    for (uint32_t j=0;j<n;++j) same=same && h[p-j]==h[length-1-j];
    if (!same) { if (p==0) break; continue; }
    d.count=uint32_t(std::min<size_t>(limit,length-1-p));
    while (d.matched<64 && d.matched<=p && h[p-d.matched]==h[length-1-d.matched]) ++d.matched;
    d.ids.assign(h.begin()+long(p)+1,h.begin()+long(p)+1+d.count);
    return d;
  }
  return d;
}
}
int main(int argc, char** argv) {
  test_require(argc==2,"usage: ngram_ze_test KERNEL_DIR");
  auto context=test_value(ZeContext::create());
  const auto k=test_value(Qwen4ZeKernel::load(*context,argv[1],"ngram_draft"));
  test_require(k.kernel.info().spill_bytes==0,"ngram_draft spills");
  std::mt19937 rng(7);
  auto history_b=test_value(ZeBuffer::create(*context,4096*4));
  auto out=test_value(ZeBuffer::create(*context,80*4)), params=test_value(ZeBuffer::create(*context,16));
  for (const uint32_t length:{1u,2u,5u,40u,300u,2000u,4000u}) {
    for (const uint32_t alphabet:{2u,5u,50u,100000u}) {   // heavy repeats down to none
      for (const uint32_t n:{1u,3u,6u}) {
        std::vector<uint32_t> h(length);
        for (auto& v:h) v=uint32_t(rng()%alphabet);
        // Plant the sequence's tail earlier, so long matches occur.
        if (length>200 && alphabet>=50) for (uint32_t i=0;i<20;++i) h[length-1-i]=h[length/2-i];
        std::copy(h.begin(),h.end(),history_b.data<uint32_t>());
        params.data<uint32_t>()[0]=length, params.data<uint32_t>()[1]=n, params.data<uint32_t>()[2]=7;
        auto batch=test_value(ZeBatch::create(*context,1));
        test_ok(batch.add("ngram",k.kernel,{1,1,1},{128,1,1},
            {history_b,out,params}));
        test_ok(batch.prepare());
        test_ok(batch.run());
        const Draft want=reference(h,n,7);
        const std::string at=" length "+std::to_string(length)+" alphabet "+std::to_string(alphabet)+" n "+std::to_string(n);
        test_require(out.data<uint32_t>()[0]==want.count,"count"+at);
        test_require(out.data<uint32_t>()[1]==want.matched,"matched"+at);
        for (uint32_t i=0;i<want.count;++i) test_require(out.data<uint32_t>()[2+i]==want.ids[i],"token "+std::to_string(i)+at);
      }
    }
  }
}

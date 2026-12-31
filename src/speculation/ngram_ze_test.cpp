// ngram_draft against a plain reference: the most recent earlier position whose n tokens equal the sequence's last n,
// the tokens after it (at most the limit, never past the pending token) and the matched length (at most 64).
#include "runner/kernel.hpp"
#include "runner/test_support.hpp"
#include "ze/batch.hpp"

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
  constexpr uint32_t kOut=600, kUnset=0xA5A5A5A5u;
  auto history_b=test_value(ZeBuffer::create(*context,4096*4));
  auto out=test_value(ZeBuffer::create(*context,kOut*4)), params=test_value(ZeBuffer::create(*context,16));
  auto batch=test_value(ZeBatch::create(*context,1));
  test_ok(batch.add("ngram",k.kernel,{1,1,1},{128,1,1},{history_b,out,params}));
  test_ok(batch.prepare());
  const auto check=[&](const std::vector<uint32_t>& h, uint32_t n, uint32_t limit, const std::string& name) {
    std::copy(h.begin(),h.end(),history_b.data<uint32_t>());
    params.data<uint32_t>()[0]=uint32_t(h.size()), params.data<uint32_t>()[1]=n, params.data<uint32_t>()[2]=limit;
    std::fill(out.data<uint32_t>(),out.data<uint32_t>()+kOut,kUnset);
    test_ok(batch.run());
    const Draft want=reference(h,n,limit);
    const std::string at=name+" length "+std::to_string(h.size())+" n "+std::to_string(n)+" limit "+std::to_string(limit);
    test_require(out.data<uint32_t>()[0]==want.count,"count "+at);
    test_require(out.data<uint32_t>()[1]==want.matched,"matched "+at);
    for (uint32_t i=0;i<want.count;++i) test_require(out.data<uint32_t>()[2+i]==want.ids[i],"token "+std::to_string(i)+" "+at);
    for (uint32_t i=2+want.count;i<kOut;++i) test_require(out.data<uint32_t>()[i]==kUnset,"wrote past the draft "+at);
  };
  const auto random=[&](uint32_t length, uint32_t alphabet) {
    std::vector<uint32_t> h(length);
    for (auto& v:h) v=uint32_t(rng()%alphabet);
    return h;
  };
  for (const uint32_t length:{1u,2u,5u,40u,300u,2000u,4000u}) {
    for (const uint32_t alphabet:{2u,5u,50u,100000u}) {   // heavy repeats down to none
      for (const uint32_t n:{1u,3u,6u}) {
        auto h=random(length,alphabet);
        // Plant the sequence's tail earlier, so long matches occur.
        if (length>200 && alphabet>=50) for (uint32_t i=0;i<20;++i) h[length-1-i]=h[length/2-i];
        check(h,n,7,"random "+std::to_string(alphabet));
      }
    }
  }
  // Every length around the 8 lanes of a thread and the 128 of the group.
  for (uint32_t length=1;length<=270;++length)
    for (const uint32_t n:{1u,2u,3u}) check(random(length,3),n,8,"short");
  // Lookups that find nothing, and arguments at their edges.
  for (const uint32_t n:{0u,39u,40u,41u}) check(random(40,2),n,8,"edge n");
  check(random(1000,2),3,0,"no draft asked for");
  // One token repeated: every position matches, so the last one wins; matched stops at 64.
  const std::vector<uint32_t> same(1500,9);
  for (const uint32_t n:{1u,2u,7u,64u,65u,200u,1499u}) check(same,n,8,"one token");
  // A period: matches are long, the draft is longer than the group's 128 lanes.
  for (const uint32_t period:{3u,64u,65u,129u,300u,500u}) {
    std::vector<uint32_t> h(1400);
    const auto unit=random(period,100000);
    for (size_t i=0;i<h.size();++i) h[i]=unit[i%period];
    for (const uint32_t n:{1u,6u,70u})
      for (const uint32_t limit:{1u,127u,128u,129u,257u,500u}) check(h,n,limit,"period "+std::to_string(period));
  }
  // The only repeat of the tail, at the very start and then one token later; its match ends at the start.
  for (const uint32_t n:{1u,2u,6u,20u}) {
    for (const uint32_t at:{0u,1u,62u,63u,64u,500u}) {
      std::vector<uint32_t> h(1000);
      for (size_t i=0;i<h.size();++i) h[i]=uint32_t(1000+i);
      for (uint32_t i=0;i<n;++i) h[at+i]=h[h.size()-n+i];
      check(h,n,8,"planted at "+std::to_string(at));
    }
  }
  // All but one token of the tail repeats: the last one that differs must reject the position.
  for (const uint32_t n:{2u,3u,9u}) {
    for (uint32_t broken=0;broken<n;++broken) {
      std::vector<uint32_t> h(600);
      for (size_t i=0;i<h.size();++i) h[i]=uint32_t(1000+i);
      for (uint32_t i=0;i<n;++i) h[100+i]=h[h.size()-n+i];
      h[100+broken]=7;
      check(h,n,8,"broken at "+std::to_string(broken));
    }
  }
}

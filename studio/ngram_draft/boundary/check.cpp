// ngram_draft with its history, and its output, across a 4 GiB address boundary, against the CPU. A lost carry lands in
// the mapped copy 4 GiB lower (ZeBoundaryMemory), so a broken kernel gives wrong words, not a fault.
//   check KERNEL.bin
// Build from the repository root, after the engine is built:
//   g++ -std=gnu++23 -O2 -fno-exceptions -Isrc studio/ngram_draft/boundary/check.cpp build/libqwen4_ze.a \
//     build/libzero_ze.a build/libzero_core.a build/librapidyaml.a build/libsimdjson.a -lze_loader -o build/ngram-boundary
#include "runner/test_support.hpp"
#include "ze/batch.hpp"
#include "ze/boundary.hpp"
#include <algorithm>
#include <cstdio>

using namespace zero;
namespace {
constexpr uint32_t kOut=320, kUnset=0xA5A5A5A5u, kTokens=2048;

std::vector<uint32_t> expected(const std::vector<uint32_t>& h, uint32_t n, uint32_t limit) {
  std::vector<uint32_t> out(kOut,kUnset);
  uint32_t count=0, matched=0;
  const size_t length=h.size();
  if (n>=1 && length>=size_t(n)+1)
    for (size_t p=length-2;p+1>=n;--p) {
      bool same=true;
      for (uint32_t j=0;j<n;++j) same=same && h[p-j]==h[length-1-j];
      if (!same) { if (p==0) break; continue; }
      count=uint32_t(std::min<size_t>(limit,length-1-p));
      while (matched<64 && matched<=p && h[p-matched]==h[length-1-matched]) ++matched;
      for (uint32_t i=0;i<count;++i) out[2+i]=h[p+1+i];
      break;
    }
  out[0]=count, out[1]=matched;
  return out;
}
}

int main(int argc,char** argv) {
  test_require(argc==2,"check KERNEL.bin");
  auto context=test_value(ZeContext::create());
  auto& c=*context;
  auto module=test_value(ZeModule::load(c,argv[1]));
  auto kernel=test_value(module.kernel("ngram_draft"));
  auto params=test_value(ZeBuffer::create(c,16));
  // Limit 8, as the engine passes, copies in one round: its output's boundary falls between the second and third token.
  // Limit 300 takes three rounds: its boundary falls before token 200, in the second.
  struct Output { uint32_t limit; std::unique_ptr<ZeBoundaryMemory> memory; ZeBuffer view; };
  std::vector<Output> outputs;
  for (const auto& [limit,below,offset]:{std::array<uint32_t,3>{8,256,240},std::array<uint32_t,3>{300,1024,216}}) {
    auto memory=test_value(ZeBoundaryMemory::create(c,4096,below));
    auto view=test_value(ZeBuffer::view(memory->buffer(),offset,kOut*4));
    outputs.push_back({limit,std::move(memory),std::move(view)});
  }

  std::mt19937 rng(7);
  size_t wrong=0, cases=0;
  // The boundary lies before token `split`: splits every 256 bytes.
  for (const uint32_t split:{64u,128u,512u,1024u,1984u}) {
    auto memory=test_value(ZeBoundaryMemory::create(c,kTokens*4,split*4));
    const auto history=test_value(ZeBuffer::view(memory->buffer(),0,kTokens*4));
    std::vector<ZeBatch> batches;
    for (const auto& out:outputs) {
      auto batch=test_value(ZeBatch::create(c,1));
      test_ok(batch.add("ngram",kernel,{1,1,1},{128,1,1},{history,out.view,params}));
      test_ok(batch.prepare());
      batches.push_back(std::move(batch));
    }
    // Sequences that end around the split, so that the key, matched and copy loads cross it, and longer ones,
    // in which the search and the verify loads do.
    std::vector<uint32_t> lengths;
    for (const int past:{-3,0,1,2,5,9,33,64,70,200}) lengths.push_back(uint32_t(int(split)+past));
    lengths.push_back(split*2), lengths.push_back(kTokens);
    for (const uint32_t length:lengths) {
      if (length<1 || length>kTokens) continue;
      // Every position matches up to its phase (period 5), one token repeated, 4 tokens, distinct with one repeat of
      // the last 70 tokens: just before the split, or 150 before it, so that a long copy crosses in a later round.
      for (const char* kind:{"period","one","four","planted","early"}) {
        std::vector<uint32_t> h(length);
        for (uint32_t i=0;i<length;++i)
          h[i]=kind[1]=='e' ? i%5 : kind[1]=='n' ? 7u : kind[1]=='o' ? uint32_t(rng()%4) : 1000+i;
        if (kind[1]=='l' && length>140)
          for (uint32_t i=0;i<70;++i) if (split>=75 && split-35+i<length-70) h[split-35+i]=h[length-70+i];
        if (kind[1]=='a' && split>=220 && length>=split-80)
          for (uint32_t i=0;i<70;++i) h[split-220+i]=h[length-70+i];
        test_ok(c.copy(history.mapped(),h.data(),length*4));
        for (const uint32_t n:{1u,2u,6u,40u,64u})
          for (size_t o=0;o<outputs.size();++o) {
            ++cases;
            params.data<uint32_t>()[0]=length, params.data<uint32_t>()[1]=n, params.data<uint32_t>()[2]=outputs[o].limit;
            std::vector<uint32_t> got(kOut,kUnset);
            test_ok(c.copy(outputs[o].view.mapped(),got.data(),kOut*4));
            test_ok(batches[o].run());
            test_ok(c.copy(got.data(),outputs[o].view.mapped(),kOut*4));
            if (got!=expected(h,n,outputs[o].limit)) {
              if (wrong++<5) std::printf("WRONG split %u %s length %u n %u limit %u\n",split,kind,length,n,outputs[o].limit);
            }
          }
      }
    }
  }
  std::printf("%zu cases, %zu wrong\n",cases,wrong);
  return wrong ? 1 : 0;
}

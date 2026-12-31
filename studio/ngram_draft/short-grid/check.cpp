// ngram_draft at every length 0..64 and every n 0..64, on three kinds of history, limit 8 as the engine passes it.
// Each kernel's output is compared with the CPU's, and each is timed on a plain list of back-to-back calls, as
// ze_studio's timed list would make every call miss the L2.
//   check CALLS ROUNDS RESULTS.tsv CASES KERNEL.bin...      the first kernel is the baseline
// CASES is "all", or a comma list of history:length:n, such as "one:46:48,distinct:36:0".
// Build from the repository root, after the engine is built:
//   g++ -std=gnu++23 -O2 -fno-exceptions -Isrc studio/ngram_draft/short-grid/check.cpp build/libqwen4_ze.a \
//     build/libzero_ze.a build/libzero_core.a build/librapidyaml.a build/libsimdjson.a -lze_loader -o build/ngram-grid
#include "runner/test_support.hpp"
#include "ze/batch.hpp"
#include <algorithm>
#include <chrono>
#include <cstdio>

using namespace zero;
namespace {
constexpr uint32_t kMax=64, kLimit=8, kOut=16, kUnset=0xA5A5A5A5u;

std::vector<uint32_t> expected(const std::vector<uint32_t>& h, uint32_t n) {
  std::vector<uint32_t> out(kOut,kUnset);
  uint32_t count=0, matched=0;
  const size_t length=h.size();
  if (n>=1 && length>=size_t(n)+1)
    for (size_t p=length-2;p+1>=n;--p) {
      bool same=true;
      for (uint32_t j=0;j<n;++j) same=same && h[p-j]==h[length-1-j];
      if (!same) { if (p==0) break; continue; }
      count=uint32_t(std::min<size_t>(kLimit,length-1-p));
      while (matched<64 && matched<=p && h[p-matched]==h[length-1-matched]) ++matched;
      for (uint32_t i=0;i<count;++i) out[2+i]=h[p+1+i];
      break;
    }
  out[0]=count, out[1]=matched;
  return out;
}
}

int main(int argc,char** argv) {
  test_require(argc>=6,"check CALLS ROUNDS RESULTS.tsv CASES KERNEL.bin...");
  const std::string only=","+std::string(argv[4])+",";
  const uint32_t calls=uint32_t(atoi(argv[1])), rounds=uint32_t(atoi(argv[2]));
  auto context=test_value(ZeContext::create());
  auto& c=*context;
  // The history starts 4 KB into its allocation, so that an address just before it is still mapped.
  auto memory=test_value(ZeBuffer::create(c,4096+4096*4));
  auto history=test_value(ZeBuffer::view(memory,4096,4096*4));
  auto out=test_value(ZeBuffer::create(c,kOut*4)), params=test_value(ZeBuffer::create(c,16));

  struct Kernel {
    ZeModule module;
    ZeKernel kernel;
    ZeBatch batch;
    std::vector<double> us, ratio;
  };
  std::vector<Kernel> kernels;
  for (int a=5;a<argc;++a) {
    auto module=test_value(ZeModule::load(c,argv[a]));
    auto kernel=test_value(module.kernel("ngram_draft"));
    auto batch=test_value(ZeBatch::create(c,calls));
    for (uint32_t i=0;i<calls;++i) test_ok(batch.add("ngram",kernel,{1,1,1},{128,1,1},{history,out,params}));
    test_ok(batch.prepare());
    kernels.push_back({std::move(module),std::move(kernel),std::move(batch),{},{}});
  }
  FILE* results=std::fopen(argv[3],"w");
  test_require(results!=nullptr,"cannot write the results file");
  std::fputs("history\tlength\tn\tbase_us",results);
  for (size_t k=1;k<kernels.size();++k) std::fprintf(results,"\tspeed%zu",k);
  std::fputs("\n",results);

  std::mt19937 rng(7);
  size_t wrong=0, cases=0;
  for (const char* kind:{"distinct","four","one"})
    for (uint32_t length=0;length<=kMax;++length) {
      std::vector<uint32_t> h(length);
      for (uint32_t i=0;i<length;++i)
        h[i]=kind[0]=='d' ? 1000+i : kind[0]=='f' ? uint32_t(rng()%4) : 7u;
      std::copy(h.begin(),h.end(),history.data<uint32_t>());
      for (uint32_t n=0;n<=kMax;++n) {
        const std::string label=","+std::string(kind)+":"+std::to_string(length)+":"+std::to_string(n)+",";
        if (only!=",all," && only.find(label)==std::string::npos) continue;
        ++cases;
        params.data<uint32_t>()[0]=length, params.data<uint32_t>()[1]=n, params.data<uint32_t>()[2]=kLimit;
        const auto want=expected(h,n);
        for (auto& k:kernels) {
          std::fill_n(out.data<uint32_t>(),kOut,kUnset);
          test_ok(k.batch.run());
          if (!std::equal(want.begin(),want.end(),out.data<uint32_t>())) {
            if (wrong++<10) std::printf("WRONG kernel %zd, %s length %u n %u\n",&k-kernels.data(),kind,length,n);
          }
          k.us.clear(), k.ratio.clear();
        }
        for (uint32_t r=0;r<rounds;++r) {
          std::vector<double> us(kernels.size());
          for (size_t j=0;j<kernels.size();++j) {
            const size_t i=(r+j)%kernels.size();
            test_ok(kernels[i].batch.run());  // warms the caches and the clock
            const auto start=std::chrono::steady_clock::now();
            test_ok(kernels[i].batch.run());
            us[i]=std::chrono::duration<double,std::micro>(std::chrono::steady_clock::now()-start).count()/calls;
          }
          for (size_t i=0;i<kernels.size();++i) kernels[i].us.push_back(us[i]), kernels[i].ratio.push_back(us[0]/us[i]);
        }
        auto median=[](std::vector<double>& v) { std::ranges::sort(v); return v[v.size()/2]; };
        std::fprintf(results,"%s\t%u\t%u\t%.4f",kind,length,n,median(kernels[0].us));
        for (size_t k=1;k<kernels.size();++k) std::fprintf(results,"\t%.4f",median(kernels[k].ratio));
        std::fputs("\n",results);
      }
      std::fflush(results);
    }
  std::fclose(results);
  std::printf("%zu cases, %zu kernels, %zu wrong outputs\n",cases,kernels.size(),wrong);
  return wrong ? 1 : 0;
}

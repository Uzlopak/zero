// Runs the kernel opcodes_pow (pow.cl) on many pairs of every class and scores each form against std::pow in double.
// usage: ze_opcodes_pow [--kernels DIR]    (DIR: build/studio/_opcodes, with pow/base and pow/fast)
#include "pow.hpp"
#include "runner/kernel.hpp"
#include "ze/batch.hpp"
#include <algorithm>
#include <array>
#include <cmath>
#include <cstdio>
#include <iostream>
#include <string>
#include <thread>
#include <vector>

namespace zero::opcodes {
namespace {
constexpr size_t kChunk=size_t(1)<<22, kChunks=4, kForms=std::size(kPowForms);

Status variant(ZeContext& ze, const std::string& root, const char* name, const char* title) {
  ZERO_ASSIGN(kernel,Qwen4ZeKernel::load(ze,root+"/pow/"+name,"opcodes_pow"));
  ZERO_ASSIGN(a,ZeBuffer::create(ze,kChunk*4,ZeMemory::device));
  ZERO_ASSIGN(b,ZeBuffer::create(ze,kChunk*4,ZeMemory::device));
  ZERO_ASSIGN(c,ZeBuffer::create(ze,kChunk*kForms*4,ZeMemory::device));
  ZERO_ASSIGN(back,ZeBuffer::create(ze,kChunk*kForms*4));
  ZERO_ASSIGN(batch,ZeBatch::create(ze,1));
  ZERO_CHECK(batch.add("pow",kernel.kernel,{uint32_t(kChunk/8),1,1},{8,1,1},{a,b,c}));
  ZERO_CHECK(batch.prepare());
  const size_t workers=std::max(1u,std::thread::hardware_concurrency());
  std::vector<float> x(kChunk), y(kChunk);

  std::printf("\n%s\n%-30s %-30s %11s %11s %9s %13s\n",title,"inputs","form","rounded %","> 1 ulp %","max ulp","max relative");
  for (size_t cls=0;cls<kPowClasses;++cls) {
    std::vector<std::array<PowTally,kForms>> scores(workers);
    for (size_t chunk=0;chunk<kChunks;++chunk) {
      for (size_t i=0;i<kChunk;++i) std::tie(x[i],y[i])=pow_pair(cls,chunk*kChunk+i);
      ZERO_CHECK(ze.copy(a.mapped(),x.data(),a.size()));
      ZERO_CHECK(ze.copy(b.mapped(),y.data(),b.size()));
      ZERO_CHECK(batch.run());
      ZERO_CHECK(ze.copy(back.mapped(),c.mapped(),back.size()));
      const float* out=back.data<float>();
      std::vector<std::jthread> threads;
      for (size_t t=0;t<workers;++t)
        threads.emplace_back([&,t,out] {
          for (size_t i=t*kChunk/workers;i<(t+1)*kChunk/workers;++i) {
            const double exact=std::pow(double(x[i]),double(y[i]));
            for (size_t f=0;f<kForms;++f) scores[t][f].add(x[i],y[i],out[i*kForms+f],exact);
          }
        });
    }
    for (size_t f=0;f<kForms;++f) {
      PowTally all;
      for (const auto& score:scores) all.merge(score[f]);
      std::printf("%-30.*s %-30.*s %11.4f %11.4f %9.3g %12.3g%%",int(pow_classes()[cls].size()),pow_classes()[cls].data(),
                  int(kPowForms[f].size()),kPowForms[f].data(),100.0*double(all.ulps.rounded)/double(all.ulps.count),
                  100.0*double(all.ulps.over_one)/double(all.ulps.count),all.ulps.worst,100*all.relative);
      if (all.ulps.wrong) std::printf("  wrong kind: %llu",static_cast<unsigned long long>(all.ulps.wrong));
      std::printf("  (x=%.9g y=%.9g)\n",double(all.x),double(all.y));
    }
    std::fflush(stdout);
  }
  return {};
}

Status run(int argc, char** argv) {
  std::string root="build/studio/_opcodes";
  if (argc==3 && std::string(argv[1])=="--kernels") root=argv[2];
  else if (argc!=1) return failure("usage: ze_opcodes_pow [--kernels DIR]");
  ZERO_ASSIGN(ze,ZeContext::create());
  ZERO_CHECK(variant(*ze,root,"base","compiled with the default flags"));
  return variant(*ze,root,"fast","compiled with -cl-fast-relaxed-math");
}
}
}

int main(int argc, char** argv) {
  if (const auto status=zero::opcodes::run(argc,argv); !status) {
    std::cerr<<"ze_opcodes_pow: "<<status.error().message<<'\n';
    return 1;
  }
  return 0;
}

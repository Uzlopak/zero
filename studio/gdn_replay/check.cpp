// GPU time of a verify round's delta nets, 30 layers: gdn_accept then a deferred gdn, against gdn_replay, which applies the
// round before's accepted tokens itself. Bits are checked by src/layers/gdn_replay_test.cpp. Not part of the build.
// Usage: check KERNEL_DIR   (gdn_replay.bin, and gdn.bin and gdn_accept.bin of the old pair; README.md)
#include "runner/kernel.hpp"
#include "runner/test_support.hpp"
#include "ze/batch.hpp"

#include <algorithm>
#include <cmath>
#include <cstdio>
using namespace zero;
int main(int argc,char** argv) {
  test_require(argc==2,"usage: check KERNEL_DIR");
  auto context=test_value(ZeContext::create());
  auto& c=*context;
  const auto gdn=test_value(Qwen4ZeKernel::load(c,argv[1],"gdn")), accept=test_value(Qwen4ZeKernel::load(c,argv[1],"gdn_accept"));
  const auto replay=test_value(Qwen4ZeKernel::load(c,argv[1],"gdn_replay"));
  constexpr uint32_t H=32, K=16, W=128, rows=H*W, M=8, layers=30;
  const auto u=[](uint32_t v) { return ZeArg::u32(v); };
  std::mt19937 rng(7);
  const auto dt=qwen4_test_upload(c,std::vector<float>(H,.5f));
  auto rates=qwen4_test_noise(rng,H,1.f);
  for (auto& v:rates) v=-std::abs(v)-.01f;
  const auto a=qwen4_test_upload(c,rates);
  const auto device=[&](size_t floats,float scale) {
    const auto noise=qwen4_test_noise(rng,floats,scale);
    auto b=test_value(ZeBuffer::create(c,floats*4,ZeMemory::device));
    test_ok(c.copy(b.data<char>(),noise.data(),floats*4));
    return b;
  };
  struct Layer { ZeBuffer state,x,alpha,beta,deltas,y,log; };
  std::vector<Layer> net;
  for (uint32_t i=0;i<layers;++i)
    net.push_back({device(size_t(rows)*W,.1f),device(M*(H+2*K)*W,.12f),device(M*H,2.f),device(M*H,2.f),
                   device(M*rows,.1f),device(M*rows,.1f),device(2*M*H*272,.1f)});
  for (const auto [m,k]:{std::pair{2u,1u},{2u,2u},{3u,2u},{4u,2u},{4u,4u},{8u,3u},{8u,8u}}) {
    const auto step=qwen4_test_upload(c,std::vector<uint32_t>{39,m,0,0}), commit=qwen4_test_upload(c,std::vector<uint32_t>{31,k,0,0});
    const auto pending=qwen4_test_upload(c,std::vector<uint32_t>{k,0});
    ZeBatch batches[3]{test_value(ZeBatch::create(c,layers)),test_value(ZeBatch::create(c,layers)),test_value(ZeBatch::create(c,layers))};
    for (uint32_t i=0;i<layers;++i) {
      auto& l=net[i];
      test_ok(batches[0].add("gdn_accept",accept.kernel,{8,H,1},{128,1,1},{l.x,dt,a,l.state,l.alpha,l.deltas,commit,u(H),u(K)},i+1==layers));
      test_ok(batches[1].add("gdn",gdn.kernel,{2,H,1},{128,1,1},{l.x,dt,a,l.y,l.state,l.alpha,l.beta,l.deltas,step,u(H),u(K),u(2)}));
      test_ok(batches[2].add("gdn_replay",replay.kernel,{2,H,1},{128,1,1},{l.x,dt,a,l.y,l.state,l.alpha,l.beta,l.log,step,pending,u(H),u(K)}));
    }
    std::vector<double> ms[3];
    for (auto& b:batches) test_ok(b.prepare());
    for (int r=0;r<150;++r)
      for (int j=0;j<3;++j) { test_ok(batches[j].run(true)); ms[j].push_back(test_value(batches[j].timings()).total_ms); }
    for (auto& v:ms) std::ranges::nth_element(v,v.begin()+75);
    const double chain=ms[0][75]+ms[1][75];
    std::printf("new %u accepted %u: gdn_accept %.2f + gdn %.2f = %.2f ms, gdn_replay %.2f ms, saves %.2f ms\n",m,k,ms[0][75],ms[1][75],chain,
                ms[2][75],chain-ms[2][75]);
  }
}

// bits OLD_DIR NEW_DIR TOKENS [HEADS [CHANNELS]]: compares the history of two kernels bit for bit, 20 rounds.
#include "runner/kernel.hpp"
#include "runner/test_support.hpp"
#include "ze/batch.hpp"
#include <cstdio>
#include <cstring>
#include <map>
using namespace zero;
int main(int argc,char** argv) {
  auto context=test_value(ZeContext::create()); auto& c=*context;
  const Qwen4ZeKernel k[2]={test_value(Qwen4ZeKernel::load(c,argv[1],"conv_commit")),test_value(Qwen4ZeKernel::load(c,argv[2],"conv_commit"))};
  const uint32_t H=argc>4?atoi(argv[4]):64, T=atoi(argv[3]); const uint32_t C=argc>5?atoi(argv[5]):H*128; std::mt19937 rng(5);
  const auto u=[](uint32_t v){return ZeArg::u32(v);};
  const auto x=qwen4_test_upload(c,qwen4_test_noise(rng,size_t(T)*C+64,1.f));
  const auto h0=qwen4_test_noise(rng,H*384,1.f);
  const auto step=qwen4_test_upload(c,std::vector<uint32_t>{0,T,897988541,0});
  std::vector<float> y[2],h[2]; int bad=0; std::map<std::pair<int,int>,int> where; int hb=0;
  for (int r=0;r<20;++r) { for (int j=0;j<2;++j) {
    auto yb=qwen4_test_upload(c,std::vector<float>(size_t(T)*H*128+64,-7.f)), hb2=qwen4_test_upload(c,h0);
    auto b=test_value(ZeBatch::create(c,1));
    test_ok(b.add("conv_commit",k[j].kernel,{(C+127)/128,1,1},{128,1,1},{x,hb2,step,u(C)},true)); test_ok(b.prepare()); test_ok(b.run(false));
    y[j].resize(size_t(T)*H*128+64); h[j].resize(H*384);
    test_ok(c.copy(y[j].data(),yb.data<char>(),y[j].size()*4)); test_ok(c.copy(h[j].data(),hb2.data<char>(),h[j].size()*4)); }
    for (size_t i=0;i<y[0].size();++i) if (std::memcmp(&y[0][i],&y[1][i],4)) { ++bad; where[{int(i/(H*128)),int(i/128%H)}]++; }
    for (size_t i=0;i<h[0].size();++i) if (std::memcmp(&h[0][i],&h[1][i],4)) ++hb; }
  std::printf("T %u heads %u: %d wrong y, %d wrong history\n",T,H,bad,hb); int n=0;
  for (auto& [p,v]:where) if (n++<12) std::printf("  token %d head %d: %d\n",p.first,p.second,v);
}

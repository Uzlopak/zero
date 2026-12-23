// ple_gate with its three norms built in, against the four kernels it replaces (hc_norm x3 and ple_gate): bits, then GPU time.
// Not part of the build. Usage: check KERNEL_DIR FUSED.bin GROUP...   (pairs of a fused kernel and its group size; ../README.md)
#include "runner/kernel.hpp"
#include "runner/test_support.hpp"
#include "ze/batch.hpp"
#include <algorithm>
#include <cstdio>
#include <cstdlib>
#include <cstring>
using namespace zero;
int main(int argc,char** argv) {
  test_require(argc>=4 && argc%2==0,"usage: check KERNEL_DIR FUSED.bin GROUP...");
  auto context=test_value(ZeContext::create()); auto& c=*context;
  const auto norm=test_value(Qwen4ZeKernel::load(c,argv[1],"hc_norm")), gate=test_value(Qwen4ZeKernel::load(c,argv[1],"ple_gate"));
  struct Fused { std::string name; ZeModule module; ZeKernel kernel; uint32_t group; };
  std::vector<Fused> fused;
  for (int i=2;i<argc;i+=2) {
    auto module=test_value(ZeModule::load(c,argv[i])); auto kernel=test_value(module.kernel("ple_gate"));
    fused.push_back({argv[i],std::move(module),std::move(kernel),uint32_t(std::atoi(argv[i+1]))});
  }
  const auto u=[](uint32_t v) { return ZeArg::u32(v); };
  std::mt19937 rng(11);
  struct Shape { uint32_t width,streams,tokens; int rounds; float scale; };
  bool all=true;
  for (const Shape s:{Shape{128,4,2,0,1.f},{256,3,5,0,1.f},{2176,4,3,0,1.f},{4096,1,2,0,1.f},{2048,3,5,0,1.f},{2048,4,7,0,1e-4f},{2048,4,6,0,300.f},
                      {2048,4,3,0,0.f},{0,4,2,0,1.f},{2048,4,1,400,1.f},{2048,4,2,400,1.f},{2048,4,4,400,1.f},{2048,4,8,400,1.f},{2048,4,1024,40,1.f}}) {
    const size_t row=size_t(s.width?s.width:2048)*s.streams, all_rows=row*s.tokens, guard=1024;
    const auto device=[&](const std::vector<float>& v) {
      auto b=test_value(ZeBuffer::create(c,v.size()*4,ZeMemory::device)); test_ok(c.copy(b.data<char>(),v.data(),v.size()*4)); return b; };
    const auto key=qwen4_test_noise(rng,all_rows+guard,s.scale);
    const auto residual=device(qwen4_test_noise(rng,all_rows,s.scale)), value=device(qwen4_test_noise(rng,all_rows/s.streams,1.f));
    const auto nk=device(qwen4_test_noise(rng,row,1.f)), nq=device(qwen4_test_noise(rng,row,1.f)), nc=device(qwen4_test_noise(rng,row,1.f));
    const std::vector<float> none(all_rows+guard,0.f);
    const auto raw=device(key);
    const auto key_normed=device(none), query=device(none);
    std::vector<ZeBatch> batches; std::vector<ZeBuffer> outs; outs.reserve(3*(fused.size()+1));
    for (size_t j=0;j<=fused.size();++j) {
      // the engine gives the last norm's output the raw key's memory; the timing keeps that
      outs.push_back(device(key)); outs.push_back(device(none));
      const auto &k=outs[2*j], &gated=outs[2*j+1];
      auto b=test_value(ZeBatch::create(c,4));
      if (!j) {
        const auto n=[&](const ZeBuffer& x,const ZeBuffer& w,const ZeBuffer& y,bool wait) {
          return b.add("hc_norm",norm.kernel,{s.streams*s.tokens,1,1},{32,1,1},{x,w,y,u(s.width),ZeArg::f32(1e-6f),u(s.streams)},wait); };
        test_ok(n(k,nk,key_normed,false)); test_ok(n(residual,nq,query,true));
        test_ok(b.add("ple_gate",gate.kernel,{s.streams,s.tokens,1},{128,1,1},{key_normed,query,value,gated,u(s.width),u(s.streams)}));
        test_ok(n(gated,nc,k,true));
      } else
        test_ok(b.add("fused",fused[j-1].kernel,{s.streams,s.tokens,1},{fused[j-1].group,1,1},
                      {k,residual,value,gated,k,nk,nq,nc,u(s.width),ZeArg::f32(1e-6f),u(s.streams)}));
      test_ok(b.prepare()); batches.push_back(std::move(b));
    }
    const auto read=[&](const ZeBuffer& b) { std::vector<float> v(all_rows+guard); test_ok(c.copy(v.data(),b.data<char>(),v.size()*4)); return v; };
    std::vector<std::vector<double>> ms(batches.size());
    std::vector<std::string> bits(batches.size(),"same");
    std::vector<float> first,second;
    for (int r=0;r<std::max(3,s.rounds);++r)
      for (size_t j=0;j<batches.size();++j) {
        const bool compare=r<3;
        if (compare) { test_ok(c.copy(outs[2*j].data<char>(),key.data(),key.size()*4)); test_ok(c.copy(outs[2*j+1].data<char>(),none.data(),none.size()*4)); }
        test_ok(batches[j].run(true)); ms[j].push_back(test_value(batches[j].timings()).total_ms);
        if (!compare) continue;
        const auto normed=read(outs[2*j]), gated=read(outs[2*j+1]);
        if (!j) { first=normed; second=gated; }
        else if (std::memcmp(first.data(),normed.data(),normed.size()*4) || std::memcmp(second.data(),gated.data(),gated.size()*4)) { bits[j]="DIFFERS"; all=false; }
      }
    std::printf("width %u streams %u tokens %u scale %g:",s.width,s.streams,s.tokens,s.scale);
    for (size_t j=0;j<ms.size();++j) {
      std::ranges::sort(ms[j]); const size_t n=ms[j].size();
      if (j) std::printf("  | %u %s",fused[j-1].group,bits[j].c_str());
      if (s.rounds) std::printf(" %.1f us (%.1f-%.1f)",ms[j][n/2]*1e3,ms[j][n/10]*1e3,ms[j][n*9/10]*1e3);
    }
    std::puts("");
  }
  return all?0:1;
}

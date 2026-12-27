// GPU time of gdn_decode as a plain-decode token sees it: 30 layers back to back, each with its own 2 MB state, so no
// state comes from the cache. Kernels take turns, one chain each, in rotating order. Not part of the build.
// Usage: chain ROUNDS NAME=DIR[@N[/K]]...   DIR holds gdn_decode.bin. The first entry is the reference.
//   NAME=DIR      the shipped arguments; y and state are compared with the first entry after three tokens.
//   NAME=DIR@N    a lazy-state kernel (two more arguments: log, pending), storing each layer's state every Nth token,
//                 the layers staggered: layer i owes i % N records. @N/K: every layer owes K.
// Build (from build/): g++ -O2 -std=gnu++23 -fno-exceptions -I../src ../studio/gdn_decode/chain.cpp -o OUT \
//   libqwen4_reference.a libzero_ze.a libreference_ops.a libzero_core.a libzero_jinja.a libjinja_template_json_writer.a \
//   libsimdjson.a librapidyaml.a -ldl -lze_loader
#include "runner/kernel.hpp"
#include "runner/test_support.hpp"
#include "ze/arena.hpp"
#include "ze/batch.hpp"

#include <algorithm>
#include <charconv>
#include <cstdio>
using namespace zero;

namespace {
constexpr uint32_t H=32, W=128, rows=H*W, layers=30;
constexpr size_t state_bytes=size_t(rows)*W*4, x_bytes=64*W*4, y_bytes=size_t(rows)*4, log_floats=2*8*H*272;

struct Kernel { std::string name; Qwen4ZeKernel kernel; uint32_t period=0; int fixed=-1; };
struct Layer { ZeBuffer x,dt,a,alpha,beta; };
struct Own { ZeBuffer y,state,log,pending; };
}

int main(int argc,char** argv) {
  test_require(argc>2,"usage: chain ROUNDS NAME=DIR[@N[/K]]...");
  int rounds=0;
  test_require(std::from_chars(argv[1],argv[1]+std::strlen(argv[1]),rounds).ec==std::errc() && rounds>0,"bad ROUNDS");
  auto context=test_value(ZeContext::create());
  auto& c=*context;
  std::vector<Kernel> kernels;
  for (int i=2;i<argc;++i) {
    std::string spec=argv[i];
    const size_t eq=spec.find('=');
    test_require(eq!=std::string::npos,"NAME=DIR");
    std::string name=spec.substr(0,eq), dir=spec.substr(eq+1);
    uint32_t period=0; int fixed=-1;
    if (const size_t at=dir.find('@'); at!=std::string::npos) {
      const char* p=dir.data()+at+1;
      const char* end=dir.data()+dir.size();
      auto got=std::from_chars(p,end,period);
      test_require(got.ec==std::errc() && period>0 && period<=9,"N is 1-9");
      if (got.ptr!=end && *got.ptr=='/') test_require(std::from_chars(got.ptr+1,end,fixed).ec==std::errc(),"bad K");
      test_require(fixed<int(period),"K is below N");
      dir.resize(at);
    }
    kernels.push_back({name,test_value(Qwen4ZeKernel::load(c,dir,"gdn_decode")),period,fixed});
  }
  auto arena=test_value(ZeArena::create(c));
  std::mt19937 rng(7);
  const auto device=[&](std::span<const float> values) {
    auto b=test_value(arena.take(values.size()*4));
    test_ok(c.copy(b.data<char>(),values.data(),values.size()*4));
    return b;
  };
  std::vector<Layer> net;
  std::vector<std::vector<float>> states;
  for (uint32_t i=0;i<layers;++i) {
    auto dt=qwen4_test_noise(rng,H,1.f), a=qwen4_test_noise(rng,H,1.f);
    for (auto& v:a) v=-std::abs(v)-.01f;
    net.push_back({device(qwen4_test_noise(rng,x_bytes/4,.12f)),device(dt),device(a),
                   device(qwen4_test_noise(rng,H,2.f)),device(qwen4_test_noise(rng,H,2.f))});
    states.push_back(qwen4_test_noise(rng,state_bytes/4,.1f));
  }
  const auto step=qwen4_test_upload(c,std::vector<uint32_t>{39,1,0,0});
  // A record is 272 floats a head: 128 of the key, 128 deltas, the decay, padding.
  std::vector<float> log=qwen4_test_noise(rng,log_floats,.01f);
  for (size_t at=256;at<log.size();at+=272) log[at]=.97f;
  std::vector<std::vector<Own>> own(kernels.size());
  std::vector<ZeBatch> batches;
  for (size_t k=0;k<kernels.size();++k) {
    const Kernel& kern=kernels[k];
    for (uint32_t i=0;i<layers;++i) {
      Own o{device(std::vector<float>(y_bytes/4,0.f)),device(states[i]),
            kern.period?device(log):test_value(arena.take(16)),test_value(ZeBuffer::create(c,16))};
      const uint32_t owed=kern.period?(kern.fixed>=0?uint32_t(kern.fixed):i%kern.period):0;
      auto* p=o.pending.data<uint32_t>();
      p[0]=owed; p[1]=0; p[2]=kern.period && owed+1==kern.period; p[3]=0;
      own[k].push_back(std::move(o));
    }
    batches.push_back(test_value(ZeBatch::create(c,layers)));
    for (uint32_t i=0;i<layers;++i) {
      const Layer& l=net[i];
      Own& o=own[k][i];
      if (kern.period)
        test_ok(batches[k].add("gdn_decode",kern.kernel.kernel,{2,H,1},{128,1,1},
            {l.x,l.dt,l.a,o.y,o.state,l.alpha,l.beta,step,o.log,o.pending}));
      else
        test_ok(batches[k].add("gdn_decode",kern.kernel.kernel,{2,H,1},{128,1,1},{l.x,l.dt,l.a,o.y,o.state,l.alpha,l.beta,step}));
    }
    test_ok(batches[k].prepare());
  }
  // Bits of the kernels with the shipped arguments: three tokens from the same state.
  for (int token=0;token<3;++token)
    for (size_t k=0;k<kernels.size();++k)
      if (!kernels[k].period) test_ok(batches[k].run());
  std::vector<bool> same(kernels.size(),true);
  for (size_t k=1;k<kernels.size();++k) {
    if (kernels[k].period || kernels[0].period) continue;
    for (uint32_t i=0;i<layers;++i)
      same[k]=same[k] && qwen4_test_read(c,own[k][i].y)==qwen4_test_read(c,own[0][i].y)
                      && qwen4_test_read(c,own[k][i].state)==qwen4_test_read(c,own[0][i].state);
  }
  std::vector<std::vector<double>> ms(kernels.size());
  for (int r=0;r<rounds+2;++r)
    for (size_t j=0;j<kernels.size();++j) {
      const size_t k=(j+size_t(r))%kernels.size();
      test_ok(batches[k].run(true));
      if (r>=2) ms[k].push_back(test_value(batches[k].timings()).total_ms);
    }
  double base=0;
  for (size_t k=0;k<kernels.size();++k) {
    auto& v=ms[k];
    std::ranges::sort(v);
    const double mid=v[v.size()/2];
    if (!k) base=mid;
    std::printf("%-24s %7.3f ms  p10 %7.3f  p90 %7.3f  %.3fx  %s\n",kernels[k].name.c_str(),mid,v[v.size()/10],v[v.size()*9/10],
                base/mid,!k?"reference":kernels[k].period||kernels[0].period?"not compared":same[k]?"same":"WRONG");
  }
}

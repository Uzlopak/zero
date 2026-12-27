// gdn_decode inside the delta net of 30 layers as Qwen4ZeGdn::record orders it (dense_q5k_gdn, conv, gdn_decode,
// gdn_out_sigmoid, gdn_proj), each layer with its own weights and state; and the same states back to back (`alone`).
// Usage: between ROUNDS ZE_DIR NAME=DIR[@N]...   DIR holds gdn_decode.bin, @N a lazy kernel storing every Nth token,
// layers staggered. The first entry is the reference. Not part of the build.
// Build (from build/): g++ -O2 -std=gnu++23 -fno-exceptions -I../src ../studio/gdn_decode/between.cpp -o OUT \
//   libqwen4_reference.a libzero_ze.a libreference_ops.a libzero_core.a libzero_jinja.a libjinja_template_json_writer.a \
//   libsimdjson.a librapidyaml.a -ldl -lze_loader
#include "runner/kernel.hpp"
#include "runner/test_support.hpp"
#include "ze/arena.hpp"
#include "ze/batch.hpp"
#include <algorithm>
#include <charconv>
#include <cstdio>
#include <cstring>
using namespace zero;

namespace {
constexpr uint32_t H=32,K=16,W=128,rows=H*W,layers=30,hidden=2048,channels=(2*K+H)*W,inner=H*W;
constexpr size_t state_bytes=size_t(rows)*W*4,log_floats=2*8*H*272;
struct Layer { ZeBuffer x,qkv,projected,ba_words,ba_scales,beta_alpha,conv,dt,a,norm,out_words,out_scales,low; };
struct Own { ZeBuffer history,mixed,out,state,gated,y,log,pending; };
struct Entry { std::string name; Qwen4ZeKernel kernel; uint32_t period=0; };
}

int main(int argc,char** argv) {
  test_require(argc>3,"usage: between ROUNDS ZE_DIR NAME=DIR[@N]...");
  int rounds=0;
  test_require(std::from_chars(argv[1],argv[1]+std::strlen(argv[1]),rounds).ec==std::errc() && rounds>0,"bad ROUNDS");
  auto context=test_value(ZeContext::create());
  auto& c=*context;
  const std::string ze=argv[2];
  const auto q5k=test_value(Qwen4ZeKernel::load(c,ze,"dense_q5k_gdn"));
  const auto conv=test_value(Qwen4ZeKernel::load(c,ze,"conv"));
  const auto sig=test_value(Qwen4ZeKernel::load(c,ze,"gdn_out_sigmoid"));
  const auto proj=test_value(Qwen4ZeKernel::load(c,ze,"gdn_proj"));
  std::vector<Entry> entries;
  for (int i=3;i<argc;++i) {
    std::string spec=argv[i];
    const size_t eq=spec.find('=');
    test_require(eq!=std::string::npos,"NAME=DIR");
    std::string name=spec.substr(0,eq),dir=spec.substr(eq+1);
    uint32_t period=0;
    if (const size_t at=dir.find('@'); at!=std::string::npos) {
      test_require(std::from_chars(dir.data()+at+1,dir.data()+dir.size(),period).ec==std::errc() && period>0 && period<=9,"N");
      dir.resize(at);
    }
    entries.push_back({name,test_value(Qwen4ZeKernel::load(c,dir,"gdn_decode")),period});
  }
  auto arena=test_value(ZeArena::create(c));
  std::mt19937 rng(7);
  const auto take=[&](size_t bytes) { return test_value(arena.take(bytes)); };
  const auto device=[&](std::span<const float> values) {
    auto b=take(values.size()*4);
    test_ok(c.copy(b.data<char>(),values.data(),values.size()*4));
    return b;
  };
  // Weight bytes: random, the same pool for every buffer; only the addresses differ between layers.
  std::vector<uint32_t> noise(size_t(18)<<18);
  for (auto& v:noise) v=rng();
  const auto bytes=[&](size_t n) {
    auto b=take(n);
    test_require(n<=noise.size()*4,"noise");
    test_ok(c.copy(b.data<char>(),noise.data(),n));
    return b;
  };
  std::vector<Layer> net;
  std::vector<std::vector<float>> states;
  for (uint32_t i=0;i<layers;++i) {
    auto dt=qwen4_test_noise(rng,H,1.f),a=qwen4_test_noise(rng,H,1.f);
    for (auto& v:a) v=-std::abs(v)-.01f;
    net.push_back({device(qwen4_test_noise(rng,hidden,.5f)),bytes(size_t(channels+inner)*(hidden/256)*176),
        take((channels+inner)*4),bytes(64*hidden),bytes(64*hidden/32*2),take(64*4),
        device(qwen4_test_noise(rng,channels*4,.3f)),device(dt),device(a),device(qwen4_test_noise(rng,W,.5f)),
        bytes(size_t(hidden)*inner),bytes(size_t(hidden)*inner/32*2),device(qwen4_test_noise(rng,260,.1f))});
    states.push_back(qwen4_test_noise(rng,state_bytes/4,.1f));
  }
  const auto step=qwen4_test_upload(c,std::vector<uint32_t>{39,1,0,0});
  std::vector<float> log=qwen4_test_noise(rng,log_floats,.01f);
  for (size_t at=256;at<log.size();at+=272) log[at]=.97f;
  std::vector<std::vector<Own>> own(entries.size());
  std::vector<std::array<ZeBatch,2>> batches;
  for (size_t k=0;k<entries.size();++k) {
    const Entry& e=entries[k];
    for (uint32_t i=0;i<layers;++i) {
      Own o{take(channels*3*4),take(channels*4),take(inner*4),device(states[i]),take(inner*4),take(4*hidden*4),
            e.period?device(log):take(16),test_value(ZeBuffer::create(c,16))};
      test_ok(c.fill_zero(o.history.data<char>(),o.history.size()));
      test_ok(c.fill_zero(o.y.data<char>(),o.y.size()));
      const uint32_t owed=e.period?i%e.period:0;
      auto* p=o.pending.data<uint32_t>();
      p[0]=owed; p[1]=0; p[2]=e.period && owed+1==e.period; p[3]=0;
      own[k].push_back(std::move(o));
    }
    batches.push_back({test_value(ZeBatch::create(c,layers*5)),test_value(ZeBatch::create(c,layers))});
    for (uint32_t mode=0;mode<2;++mode) {
      ZeBatch& b=batches[k][mode];
      for (uint32_t i=0;i<layers;++i) {
        const Layer& l=net[i];
        Own& o=own[k][i];
        const ZeArg alpha(l.beta_alpha,H*4);
        if (mode==0) {
          test_ok(b.add("dense_q5k_gdn",q5k.kernel,{(channels+inner+2*H)/8,1,1},{64,1,1},
              {l.x,l.qkv,l.projected,l.ba_words,l.ba_scales,l.beta_alpha}));
          test_ok(b.add("conv",conv.kernel,{2*K+H,1,1},{128,1,1},
              {l.projected,l.conv,o.mixed,o.history,step,ZeArg::u32(2*K+H),ZeArg::u32(2*K),ZeArg::u32(0)}));
        }
        // Alone, the mixed input is what the layer's conv left in the interleaved run.
        if (e.period)
          test_ok(b.add("gdn_decode",e.kernel.kernel,{2,H,1},{128,1,1},
              {o.mixed,l.dt,l.a,o.out,o.state,alpha,l.beta_alpha,step,o.log,o.pending}));
        else
          test_ok(b.add("gdn_decode",e.kernel.kernel,{2,H,1},{128,1,1},
              {o.mixed,l.dt,l.a,o.out,o.state,alpha,l.beta_alpha,step}));
        if (mode==0) {
          test_ok(b.add("gdn_out_sigmoid",sig.kernel,{(H+15)/16,1,1},{128,1,1},
              {o.out,l.norm,ZeArg(l.projected,channels*4),o.gated,step,ZeArg::u32(H)}));
          test_ok(b.add("gdn_proj",proj.kernel,{hidden/32,1,1},{128,1,1},
              {o.gated,l.out_words,l.out_scales,o.y,ZeArg(l.low,256*4)}));
        }
      }
      test_ok(b.prepare());
    }
  }
  for (uint32_t mode=0;mode<2;++mode) {
    std::vector<std::vector<double>> ms(entries.size());
    for (int r=0;r<rounds+3;++r)
      for (size_t j=0;j<entries.size();++j) {
        const size_t k=(j+size_t(r))%entries.size();
        test_ok(batches[k][mode].run(true));
        if (r>=3) ms[k].push_back(test_value(batches[k][mode].timings()).total_ms);
      }
    std::printf("%s\n",mode?"gdn_decode back to back, 30 layers":"delta net of 30 layers, five kernels a layer");
    double base=0;
    for (size_t k=0;k<entries.size();++k) {
      auto& v=ms[k];
      std::ranges::sort(v);
      const double mid=v[v.size()/2];
      if (!k) base=mid;
      std::printf("  %-20s %8.3f ms  p10 %8.3f  p90 %8.3f  %.3fx  saves %6.3f ms\n",entries[k].name.c_str(),mid,
                  v[v.size()/10],v[v.size()*9/10],base/mid,base-mid);
    }
  }
}

// variants ROUNDS BASEDIR NAME=DIR...: moe_hc_pack from each DIR against the one in BASEDIR: residual, norms and the
// packed buffer bit for bit (ordinary values, both gate clamps, specials), then the wall time of a plain list of 40
// layers, as the MTP check runs them. Name the base folder again to see the noise. T=N: one token count. ROUNDS 0: bits.
//   g++ -std=c++23 -O2 -fno-exceptions -Isrc studio/moe_hc_pack/timing/variants.cpp build/libqwen4_ze.a \
//     build/libzero_ze.a build/libzero_core.a build/librapidyaml.a -lze_loader -o build/moe_hc_pack-variants
#include "runner/kernel.hpp"
#include "runner/test_support.hpp"
#include "ze/batch.hpp"

#include <algorithm>
#include <array>
#include <bit>
#include <chrono>
#include <cstdio>
#include <cstdlib>
#include <string>

using namespace zero;
namespace {
constexpr uint32_t H=2048, streams=4, used=8, rank=256, rows=rank+streams, layers=40;
struct Candidate { std::string name; Qwen4ZeKernel kernel; };
}

int main(int argc,char** argv) {
  test_require(argc>=4,"usage: variants ROUNDS BASEDIR NAME=DIR...");
  auto context=test_value(ZeContext::create()); auto& c=*context;
  const int rounds=atoi(argv[1]); const std::string base=argv[2];
  std::vector<Candidate> ways;
  ways.push_back({"base",test_value(Qwen4ZeKernel::load(c,base,"moe_hc_pack"))});
  for (int i=3;i<argc;++i) {
    const std::string s=argv[i]; const auto eq=s.find('=');
    ways.push_back({s.substr(0,eq),test_value(Qwen4ZeKernel::load(c,s.substr(eq+1),"moe_hc_pack"))});
  }
  std::vector<uint32_t> counts{1,2,3,4,8,16,32,128,512,1024};
  if (const char* one=getenv("T")) counts={uint32_t(atoi(one))};
  std::mt19937 rng(7);
  const float special[]={0.0f,-0.0f,1e-40f,-1e-40f,1.0f,-1.0f,105.0f,-105.0f,105.00001f,-105.00001f,88.7f,-88.7f,
      3.4e38f,-3.4e38f,std::bit_cast<float>(0x7f800000u),std::bit_cast<float>(0xff800000u),
      std::bit_cast<float>(0x7fc00000u),1e-38f,200.0f,-200.0f};
  const auto unit=[&] { return float(int(rng()%2001)-1000)/1000.f; };
  for (const uint32_t m:counts) {
    const size_t wide=size_t(m)*H*4;
    const auto device=[&](size_t bytes) { return test_value(ZeBuffer::create(c,bytes,ZeMemory::device)); };
    auto shared=device(wide), gate=device(size_t(m)*64), experts=device(wide*used), routes=device(size_t(m)*used*8),
        low=device(size_t(m)*rows*4), residual=device(wide*streams), packed=device(wide*streams),
        norms=device(size_t(m)*streams*4), weight=device(size_t(H)*streams*4);
    const auto upload=[&](ZeBuffer& to, const auto& values) { test_ok(c.copy(to.mapped(),values.data(),to.size())); };
    const auto record=[&](ZeBatch& batch, size_t way) {
      test_ok(batch.add("moe_hc_pack",ways[way].kernel.kernel,{m,1,1},{128,1,1},
          {residual,weight,packed,norms,shared,low,gate,experts,routes,ZeArg::f32(1e-6f)}));
    };
    const int kinds=m>32?1:3;
    for (int kind=kinds-1;kind>=0;--kind) {
      const auto value=[&](float scale) { return kind==2 && rng()%4==0 ? special[rng()%std::size(special)] : unit()*scale; };
      std::vector<float> s(wide/4), e(wide*used/4), g(size_t(m)*16), l(size_t(m)*rows), r(wide*streams/4),
          w(size_t(H)*streams), kept(wide*streams/4,0.25f);
      for (auto& v:s) v=value(3);
      for (auto& v:e) v=value(3);
      for (auto& v:r) v=value(5);
      for (auto& v:g) v=value(kind==1?130:4);
      for (auto& v:l) v=value(kind==1?130:4);
      for (auto& v:w) v=value(1);
      std::vector<uint32_t> routed(size_t(m)*used*2);
      for (uint32_t t=0;t<m;++t)
        for (uint32_t k=0;k<used;++k) {
          routed[t*2*used+k]=rng()%256;
          routed[t*2*used+used+k]=std::bit_cast<uint32_t>(value(0.5f));
        }
      if (kind==1)  // the edges themselves
        for (uint32_t t=0;t<m;++t) {
          g[t*16]=t==0?105.0f:t==1?-105.0f:130.0f;
          for (uint32_t k=0;k<streams;++k) l[t*rows+rank+k]=std::array<float,4>{105.0f,-105.0f,106.0f,-106.0f}[(k+t)%4];
        }
      upload(shared,s); upload(experts,e); upload(gate,g); upload(low,l); upload(routes,routed); upload(weight,w);
      std::vector<uint32_t> want_residual, want_norms, want_packed;
      for (size_t way=0;way<ways.size();++way) {
        auto batch=test_value(ZeBatch::create(c,2));
        record(batch,way);
        test_ok(batch.prepare());
        upload(residual,r); upload(packed,kept);
        test_ok(c.fill_zero(norms.mapped(),norms.size()));
        test_ok(batch.run());
        const auto got_residual=qwen4_test_read(c,residual), got_norms=qwen4_test_read(c,norms),
            got_packed=qwen4_test_read(c,packed);
        if (!way) { want_residual=got_residual; want_norms=got_norms; want_packed=got_packed; }
        else {
          const std::string at=ways[way].name+" at "+std::to_string(m)+" tokens, fill "+std::to_string(kind);
          test_require(got_residual==want_residual,"residual differs: "+at);
          test_require(got_norms==want_norms,"norms differ: "+at);
          test_require(got_packed==want_packed,"packed differs: "+at);
        }
      }
    }
    // SOAK=rounds: 40 dispatches of each variant a round, each on its own residual, with moe_sum beside every one and
    // no barrier between the two; every round must give the first one's bits.
    if (const char* soak=getenv("SOAK")) {
      const auto sum=test_value(Qwen4ZeKernel::load(c,base,"moe_sum"));
      auto other=device(wide), side_shared=device(wide);
      for (size_t way=1;way<ways.size();++way) {
        std::vector<ZeBuffer> kept_residual, kept_norms;
        for (uint32_t l=0;l<layers;++l) { kept_residual.push_back(device(wide*streams)); kept_norms.push_back(device(size_t(m)*streams*4)); }
        auto batch=test_value(ZeBatch::create(c,2*layers+2));
        for (uint32_t l=0;l<layers;++l) {
          test_ok(batch.add("moe_sum",sum.kernel,{H/128,m,1},{128,1,1},{side_shared,gate,experts,routes,other,ZeArg::u32(H),ZeArg::u32(used)}));
          test_ok(batch.add("moe_hc_pack",ways[way].kernel.kernel,{m,1,1},{128,1,1},
              {kept_residual[l],weight,packed,kept_norms[l],shared,low,gate,experts,routes,ZeArg::f32(1e-6f)},false));
        }
        test_ok(batch.prepare());
        std::vector<uint32_t> first_residual, first_norms;
        std::vector<float> start(wide*streams/4);
        for (auto& v:start) v=unit()*5;
        size_t wrong=0;
        for (int round=0;round<atoi(soak);++round) {
          for (uint32_t l=0;l<layers;++l) upload(kept_residual[l],start);
          test_ok(batch.run());
          for (uint32_t l=0;l<layers;++l) {
            const auto got=qwen4_test_read(c,kept_residual[l]), norms_got=qwen4_test_read(c,kept_norms[l]);
            if (first_residual.empty()) { first_residual=got; first_norms=norms_got; }
            else wrong+=got!=first_residual || norms_got!=first_norms;
          }
        }
        std::printf("%5u tokens: %s, %zu of %d dispatches differ\n",m,ways[way].name.c_str(),wrong,atoi(soak)*int(layers));
        std::fflush(stdout);
        test_require(!wrong,"soak");
      }
    }
    if (!rounds) { std::printf("%5u tokens: same bits (%d fills)\n",m,kinds); std::fflush(stdout); continue; }
    std::vector<ZeBatch> batches;
    for (size_t way=0;way<ways.size();++way) {
      batches.push_back(test_value(ZeBatch::create(c,layers+2)));
      for (uint32_t l=0;l<layers;++l) record(batches.back(),way);
      test_ok(batches.back().prepare());
    }
    const int runs=m>=128?std::max(8,rounds/8):rounds;
    std::vector<std::vector<double>> us(ways.size());
    for (int r=0;r<runs+4;++r)
      for (size_t k=0;k<ways.size();++k) {
        const size_t way=(k+r)%ways.size();
        test_ok(batches[way].run());  // warms the caches and the clock
        const auto from=std::chrono::steady_clock::now();
        test_ok(batches[way].run());
        const double t=std::chrono::duration<double,std::micro>(std::chrono::steady_clock::now()-from).count();
        if (r>=4) us[way].push_back(t/layers);
      }
    std::printf("%5u tokens",m);
    double first=0;
    for (size_t way=0;way<ways.size();++way) {
      std::ranges::nth_element(us[way],us[way].begin()+us[way].size()/2);
      const double median=us[way][us[way].size()/2];
      if (!way) first=median;
      std::printf("  %s %8.2f (%.3f)",ways[way].name.c_str(),median,first/median);
    }
    std::printf("\n"); std::fflush(stdout);
  }
}

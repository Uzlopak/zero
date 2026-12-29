// Bits and time of gdn_conv_prefill against the pair it replaces: conv over all 64 heads and gdn_prefill, against conv over
// the 32 key and query heads and gdn_conv_prefill. Compared: delta, state and the convolution's history, over two chunks in
// turn. `check [ROUNDS] [TOKENS...]`, from the root; conv and gdn_prefill are read from build/ze, the new binary from
// build/gdn_conv_prefill/kernel, or from the file GDN_CONV_BIN names. Build:
//   g++ -std=c++23 -O2 -fno-exceptions -Isrc studio/gdn_conv_prefill/check.cpp -Wl,--start-group
//     build/libqwen4_ze.a build/libzero_ze.a build/libzero_core.a build/librapidyaml.a build/libsimdjson.a -Wl,--end-group
//     -lze_loader -lpthread -o build/gdn_conv_prefill_check
#include "runner/kernel.hpp"
#include "runner/test_support.hpp"
#include "ze/batch.hpp"
#include <algorithm>
#include <chrono>
#include <cstdio>
#include <cstring>
#include <random>
#include <string>
#include <vector>
using namespace zero;

namespace {
constexpr uint32_t channels=8192, heads=64, norm_heads=32, value_heads=32, inner=4096, state_floats=32*128*128;
constexpr uint32_t max_tokens=1024;
// The model's ssm_a, one a value head (studio/gdn_prefill/bench/m1024.yaml).
constexpr uint32_t ssm_a[32]={3165528322u,3258305238u,3247694331u,3181340599u,3213105343u,3206624007u,3232828440u,3250676521u,
    3160492683u,3151938038u,3256900334u,3204885205u,3247539822u,3148348830u,3206167947u,3241922204u,3178250825u,3271697433u,
    3265425651u,3152294346u,3151489574u,3218641646u,3270751066u,3197809539u,3176320476u,3203412112u,3152047281u,3177098061u,
    3205384779u,3213140523u,3178999910u,3178611176u};
}

int main(int argc,char** argv) {
  const size_t rounds=argc>1?std::stoul(argv[1]):0;
  std::vector<uint32_t> counts;
  for (int i=2;i<argc;++i) counts.push_back(uint32_t(std::stoul(argv[i])));
  if (counts.empty()) counts={0,1,2,3,8,64,256,1024};
  auto ctx=test_value(ZeContext::create());
  auto& c=*ctx;
  auto device=[&](size_t bytes) { return test_value(ZeBuffer::create(c,bytes,ZeMemory::device)); };
  auto put=[&](const ZeBuffer& b,const void* data,size_t bytes) { test_ok(c.copy(b.data<char>(),data,bytes)); };
  auto get=[&](const ZeBuffer& b,std::vector<uint32_t>& out) { test_ok(c.copy(out.data(),b.data<char>(),out.size()*4)); };

  auto conv_module=test_value(ZeModule::load(c,"build/ze/conv.bin"));
  auto gdn_module=test_value(ZeModule::load(c,"build/ze/gdn_prefill.bin"));
  const char* chosen=std::getenv("GDN_CONV_BIN");
  auto new_module=test_value(ZeModule::load(c,chosen?chosen:"build/gdn_conv_prefill/kernel/gdn_conv_prefill.bin"));
  const auto conv=test_value(conv_module.kernel("conv"));
  const auto gdn=test_value(gdn_module.kernel("gdn_prefill"));
  const auto fused=test_value(new_module.kernel("gdn_conv_prefill"));

  std::mt19937 rng(7);
  std::normal_distribution<float> normal(0.f,1.f);
  auto noise=[&](size_t n,float scale) {
    std::vector<float> v(n);
    for (auto& x:v) x=normal(rng)*scale;
    return v;
  };
  const size_t x_bytes=size_t(max_tokens)*channels*4;
  const auto x=device(x_bytes), mixed=device(x_bytes), w=device(channels*16), dt=device(value_heads*4),
      a=device(value_heads*4), delta=device(size_t(max_tokens)*inner*4), state=device(state_floats*4),
      history=device(channels*12), alpha=device(size_t(max_tokens)*value_heads*4),
      beta=device(size_t(max_tokens)*value_heads*4), step=device(16);
  put(a,ssm_a,sizeof(ssm_a));

  auto record=[&](ZeBatch& list,bool new_way) {
    test_ok(list.add("conv",conv,{new_way?norm_heads:heads,1,1},{128,1,1},
        {x,w,mixed,history,step,ZeArg::u32(heads),ZeArg::u32(norm_heads),ZeArg::u32(0)}));
    if (new_way)
      test_ok(list.add("gdn_conv",fused,{1,value_heads,1},{128,1,1},{mixed,dt,a,delta,state,alpha,beta,step,x,w,history}));
    else test_ok(list.add("gdn",gdn,{1,value_heads,1},{128,1,1},{mixed,dt,a,delta,state,alpha,beta,step}));
  };
  std::vector<ZeBatch> pairs;
  for (const bool new_way:{false,true}) {
    auto list=test_value(ZeBatch::create(c,2));
    record(list,new_way);
    test_ok(list.prepare());
    pairs.push_back(std::move(list));
  }

  std::vector<uint32_t> want_delta(size_t(max_tokens)*inner), want_state(state_floats), want_history(channels*3);
  std::vector<uint32_t> got_delta(want_delta.size()), got_state(want_state.size()), got_history(want_history.size());
  for (const uint32_t tokens:counts) {
    size_t differ_delta=0, differ_state=0, differ_history=0;
    const auto input=noise(size_t(max_tokens)*channels*2,1.f), taps=noise(channels*4,0.5f), start=noise(state_floats,0.3f),
        past=noise(channels*3,1.f), rates=noise(size_t(max_tokens)*value_heads,1.f), gates=noise(size_t(max_tokens)*value_heads,2.f),
        bias=noise(value_heads,1.f);
    const uint32_t header[4]={0,tokens,897988541u,0};
    put(w,taps.data(),taps.size()*4); put(dt,bias.data(),bias.size()*4); put(step,header,16);
    put(alpha,rates.data(),rates.size()*4); put(beta,gates.data(),gates.size()*4);
    // Two chunks in turn from the same start: the second takes the state and history the first left.
    std::vector<std::vector<uint32_t>> kept;
    for (const bool new_way:{false,true}) {
      put(state,start.data(),start.size()*4); put(history,past.data(),past.size()*4);
      for (uint32_t chunk=0;chunk<2;++chunk) {
        put(x,input.data()+size_t(chunk)*max_tokens*channels,x_bytes);
        const std::vector<uint32_t> nan(want_delta.size(),0x7fc00000u);
        put(delta,nan.data(),nan.size()*4);
        // Whatever the new way does not convolve must not be read.
        for (size_t at=0;at<x_bytes;at+=nan.size()*4) put(ZeBuffer(test_value(ZeBuffer::view(mixed,at,nan.size()*4))),nan.data(),nan.size()*4);
        test_ok(pairs[new_way].run());
        get(delta,got_delta); get(state,got_state); get(history,got_history);
        if (!new_way) { kept.push_back(got_delta); kept.push_back(got_state); kept.push_back(got_history); }
        else {
          for (size_t i=0;i<got_delta.size();++i) differ_delta+=got_delta[i]!=kept[chunk*3][i];
          for (size_t i=0;i<got_state.size();++i) differ_state+=got_state[i]!=kept[chunk*3+1][i];
          for (size_t i=0;i<got_history.size();++i) differ_history+=got_history[i]!=kept[chunk*3+2][i];
        }
      }
    }
    std::printf("%5u tokens: delta %zu, state %zu, history %zu differ\n",tokens,differ_delta,differ_state,differ_history);
    std::fflush(stdout);
    if (differ_delta || differ_state || differ_history) return 1;
  }
  if (!rounds) return 0;

  // Time: eight layers in turn, as many times as fit a list, each pair with its own group counts. The step holds the count.
  constexpr size_t LIST=8;
  for (const uint32_t tokens:counts) {
    if (!tokens) continue;
    const uint32_t header[4]={0,tokens,897988541u,0};
    put(step,header,16);
    std::vector<ZeBatch> lists;
    for (const bool new_way:{false,true}) {
      auto list=test_value(ZeBatch::create(c,LIST*2));
      for (size_t i=0;i<LIST;++i) record(list,new_way);
      test_ok(list.prepare());
      lists.push_back(std::move(list));
    }
    for (const bool timed:{true,false}) {
      std::vector<std::vector<double>> times(lists.size());
      for (size_t round=0;round<rounds;++round)
        for (size_t kind=0;kind<lists.size();++kind) {
          const size_t which=(kind+round)%lists.size();
          double us=0;
          if (timed) {
            test_ok(lists[which].run(true));
            for (const double ms:test_value(lists[which].timings()).dispatch_ms) us+=ms*1e3;
          } else {
            const auto begin=std::chrono::steady_clock::now();
            test_ok(lists[which].run());
            us=std::chrono::duration<double,std::micro>(std::chrono::steady_clock::now()-begin).count();
          }
          times[which].push_back(us/LIST);
        }
      for (auto& t:times) std::ranges::sort(t);
      std::printf("%5u tokens, %s list: pair %8.1f us (p10 %8.1f), fused %8.1f us (p10 %8.1f): %.3fx\n",tokens,
          timed?"timed":"plain",times[0][rounds/2],times[0][rounds/10],times[1][rounds/2],times[1][rounds/10],
          times[0][rounds/2]/times[1][rounds/2]);
    }
  }
  return 0;
}

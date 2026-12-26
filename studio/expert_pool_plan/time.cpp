// Times expert_plan against expert_pool_plan on the same routes: 40 layers, 256 experts, 8 used. Weights are
// tiny, so only the planner dispatches matter. Not part of the build.
// Usage: time KERNEL_DIR   (expert_plan.bin and expert_pool_plan.bin; README.md says how to build it)
#include "runner/expert_cache.hpp"
#include "core/test_support.hpp"
#include <algorithm>
#include <cstdio>
#include <memory>
#include <random>
using namespace zero;

int main(int argc,char** argv) {
  test_require(argc==2,"expected kernel directory");
  auto ctx=test_value(ZeContext::create());
  constexpr uint32_t layers=40,experts=256,used=8;
  Qwen4Config c;
  c.hidden=c.expert_width=256;c.experts=experts;c.experts_used=used;
  auto fill=[](uint32_t,std::span<const uint32_t>,std::span<uint8_t>)->Status { return {}; };
  for (uint32_t slots:{64u,128u,192u}) for (bool pooled:{false,true}) {
    ExpertCachePolicy policy;
    policy.eviction_idle_seconds=0;
    policy.memory_reserve_mib=0;
    policy.pool_min_slots=pooled?1u:100000u;
    auto cache=test_value(ExpertCache::create(*ctx,argv[1],c,layers,slots,fill,policy));
    std::vector<std::unique_ptr<ZeBuffer>> routes,counts;
    auto decode=test_value(ZeBatch::create(*ctx,4*layers,true));
    auto prompt=test_value(ZeBatch::create(*ctx,4*layers,true));
    for (uint32_t l=0;l<layers;++l) {
      routes.push_back(std::make_unique<ZeBuffer>(test_value(ZeBuffer::create(*ctx,64))));
      counts.push_back(std::make_unique<ZeBuffer>(test_value(ZeBuffer::create(*ctx,experts*8))));
      test_ok(cache->record(decode,l,*routes[l],1));
      test_ok(cache->record(prompt,l,*counts[l],0));
    }
    test_ok(decode.prepare());
    test_ok(prompt.prepare());
    std::mt19937 random(5);
    // A decoded step picks its experts from a set of the layer, mostly the same as the step before: `fresh` of
    // the eight are drawn from all 256.
    const auto step=[&](ZeBatch& batch,double fresh) {
      for (uint32_t l=0;l<layers;++l) {
        auto* row=routes[l]->data<uint32_t>();
        std::array<bool,experts> taken{};
        for (uint32_t k=0;k<used;++k) {
          uint32_t e;
          do e=std::uniform_real_distribution<>(0,1)(random)<fresh ? random()%experts : (l*7+random()%(slots/2))%experts;
          while (taken[e]);
          taken[e]=true;
          row[k]=e;
        }
      }
      test_ok(batch.run(true));
    };
    const auto planner=[&](ZeBatch& batch) {
      const auto times=test_value(batch.timings());
      double total=0;
      for (size_t i=0;i<times.dispatch_ms.size();++i) {
        const std::string& name=batch.name(i);
        if (name=="expert_plan" || name=="expert_pool_plan") total+=times.dispatch_ms[i];
      }
      return total*1000/layers;  // microseconds a layer
    };
    for (int i=0;i<200;++i) step(decode,0.3);
    for (double fresh:{0.0,0.1,0.5}) {
      std::vector<double> us;
      for (int i=0;i<60;++i) {
        step(decode,fresh);
        if (i>=10) us.push_back(planner(decode));
      }
      std::ranges::sort(us);
      const uint64_t before=cache->reads().experts;
      for (int i=0;i<20;++i) step(decode,fresh);
      std::printf("slots %u %s decode fresh %.1f: %.1f us a layer, %.2f experts read a layer\n",slots,
                  pooled?"pooled":"layer ",fresh,us[us.size()/2],double(cache->reads().experts-before)/(20*layers));
    }
    std::vector<double> us;
    uint64_t read=0;
    for (int i=0;i<30;++i) {
      // A prompt piece: 256 rows, picks spread over most experts.
      for (uint32_t l=0;l<layers;++l) {
        auto* n=counts[l]->data<uint32_t>();
        std::fill_n(n,2*experts,0u);
        for (uint32_t t=0;t<256;++t) for (uint32_t k=0;k<used;++k) ++n[(random()%32*(k+1)+l*11)%experts];
      }
      const uint64_t before=cache->reads().experts;
      test_ok(prompt.run(true));
      if (i>=5) { us.push_back(planner(prompt)); read+=cache->reads().experts-before; }
    }
    std::ranges::sort(us);
    std::printf("slots %u %s prompt piece: %.1f us a layer, %.1f experts read a layer\n",slots,
                pooled?"pooled":"layer ",us[us.size()/2],double(read)/(us.size()*layers));
  }
}

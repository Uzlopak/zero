// Layers that share a pool of slots: the planner against the CPU rule (ExpertRule), step by step.
#include "runner/expert_cache.hpp"
#include "runner/expert_trace.hpp"
#include "core/test_support.hpp"
#include <algorithm>
#include <array>
#include <atomic>
#include <chrono>
#include <memory>
#include <numeric>
#include <random>
#include <thread>
using namespace zero;

namespace {
constexpr uint32_t layers=4,experts=16,used=2,slots=3;
constexpr size_t gu=256*136,dn=256*144;

uint8_t weight(uint32_t layer,uint32_t expert,uint32_t plane) { return uint8_t(layer*64+3*expert+plane); }

struct Fixture {
  ZeContext& ctx;
  std::unique_ptr<ExpertCache> cache;
  std::array<std::unique_ptr<ZeBuffer>,layers> routes,counts,starts,order,plan;
  std::array<std::unique_ptr<ZeBatch>,layers> decode,verify,prompt;
};

std::unique_ptr<ZeBuffer> buffer(ZeContext& ctx,size_t bytes) {
  return std::make_unique<ZeBuffer>(test_value(ZeBuffer::create(ctx,bytes)));
}

// Every expert a slot holds keeps its weights in that slot, whichever layer it belongs to.
void check_weights(Fixture& f,const ExpertRule& rule) {
  for (uint32_t pool=0;pool<2;++pool) {
    const auto planes=f.cache->planes(pool,true);
    const auto owners=rule.owners(pool);
    for (size_t s=0;s<owners.size();++s) {
      if (owners[s]<0) continue;
      const uint32_t layer=uint32_t(owners[s])/experts,e=uint32_t(owners[s])%experts;
      uint32_t p=0;
      for (const auto* plane:{planes.gate,planes.up,planes.down}) {
        std::vector<uint8_t> data(p==2?dn:gu);
        test_ok(f.ctx.copy(data.data(),plane->data<uint8_t>()+s*data.size(),data.size()));
        test_require(std::ranges::all_of(data,[&](auto v){return v==weight(layer,e,p);}),"a pool slot holds other weights");
        ++p;
      }
    }
  }
}

// The same check by the cache's own owners, for states the rule does not model. Returns each layer's experts.
std::array<std::vector<uint32_t>,layers> residents(Fixture& f) {
  std::array<std::vector<uint32_t>,layers> out;
  for (uint32_t pool=0;pool<2;++pool) {
    const auto planes=f.cache->planes(pool,true);
    const auto owners=test_value(f.cache->owners(pool));
    for (size_t s=0;s<owners.size();++s) {
      if (owners[s]<0) continue;
      const uint32_t layer=uint32_t(owners[s])/experts,e=uint32_t(owners[s])%experts;
      test_require(layer<layers && layer%2==pool,"a slot owned by a layer of the other pool");
      out[layer].push_back(e);
      uint8_t last=0;
      test_ok(f.ctx.copy(&last,planes.down->data<uint8_t>()+(s+1)*dn-1,1));
      test_require(last==weight(layer,e,2),"a slot lost its expert's weights");
    }
  }
  for (auto& list:out) std::ranges::sort(list);
  return out;
}

// An idle cache keeps each layer's best experts, and a cache short of memory each pool's best ones.
void shrink(ZeContext& ctx,const char* kernels,const Qwen4Config& c,ExpertCache::Fill fill,ExpertCachePolicy policy,
            ExpertCache::Place place) {
  using Clock=std::chrono::steady_clock;
  auto seconds=std::make_shared<std::atomic<int>>(0);
  auto free=std::make_shared<std::atomic<uint64_t>>(1ull<<40);
  policy.eviction_idle_seconds=10;
  policy.core_idle_seconds=100;
  policy.idle_core_slots=1;
  policy.memory_reserve_mib=1024;
  policy.now=[seconds]{return Clock::time_point{}+std::chrono::seconds(seconds->load());};
  policy.available=[free]()->Result<uint64_t>{return free->load();};
  Fixture f{ctx,{},{},{},{},{},{},{},{},{}};
  f.cache=test_value(ExpertCache::create(ctx,kernels,c,layers,slots,std::move(fill),policy,std::move(place)));
  for (uint32_t l=0;l<layers;++l) {
    f.routes[l]=buffer(ctx,64);
    f.decode[l]=std::make_unique<ZeBatch>(test_value(ZeBatch::create(ctx,4,true)));
    test_ok(f.cache->record(*f.decode[l],l,*f.routes[l],1));
    test_ok(f.decode[l]->prepare());
  }
  const auto decode=[&](uint32_t layer,uint32_t a,uint32_t b) {
    f.routes[layer]->data<uint32_t>()[0]=a;
    f.routes[layer]->data<uint32_t>()[1]=b;
    const uint64_t before=f.cache->reads().experts;
    test_ok(f.decode[layer]->run());
    return f.cache->reads().experts-before;
  };
  // Expert 1 of each layer is used most.
  for (uint32_t l=0;l<layers;++l) {
    for (int i=0;i<4;++i) decode(l,1,2);
    decode(l,1,3);
  }
  // The monitor, not the next request, drops an idle cache.
  const auto settles=[&](uint64_t resident) {
    const auto loads=f.cache->load_metrics();
    for (int i=0;i<500 && loads->loaded!=resident;++i) std::this_thread::sleep_for(std::chrono::milliseconds(10));
    return loads->loaded==resident;
  };
  *seconds+=11;
  test_require(settles(layers),"the idle monitor did not shrink the cache to its core");
  test_require(decode(0,1,4)==1,"the idle cache released the layer's best expert");
  auto kept=residents(f);
  for (uint32_t l=1;l<layers;++l)
    test_require(kept[l]==std::vector<uint32_t>{1},"the idle core is each layer's best expert");
  for (uint32_t l=0;l<layers;++l) { decode(l,5,6); decode(l,1,7); }
  // No free memory: the limit falls to the two experts a token uses, and each pool keeps four.
  *free=0;
  *seconds+=2;
  decode(0,1,7);
  const auto owners=test_value(f.cache->owners(0));
  test_require(owners.size()==2*slots && owners[4]<0 && owners[5]<0,"a slot past the limit is in use");
  residents(f);
  *free=1ull<<40;
  *seconds+=2;
  for (uint32_t l=0;l<layers;++l) decode(l,8,9);
  residents(f);
  // Past the core's time everything goes.
  *seconds+=200;
  test_require(settles(0),"the idle monitor kept the core past its time");
  test_require(decode(0,8,9)==2,"an idle cache kept its experts past the core's time");
  kept=residents(f);
  test_require(kept[0]==std::vector<uint32_t>{8,9} && kept[2].empty(),"only the new experts are resident");
}

void compare(Fixture& f,const ExpertRule& rule,uint32_t layer,uint32_t step) {
  const auto owners=test_value(f.cache->owners(layer));
  const auto expected=rule.owners(layer);
  test_require(std::ranges::equal(owners,expected),
               "the pooled planner chose other slots than the rule at step "+std::to_string(step)+", layer "+
                   std::to_string(layer));
}
}

int main(int argc,char** argv) {
  test_require(argc==2,"expected kernel directory");
  auto ctx=test_value(ZeContext::create());
  for (const char* name:{"expert_pool_plan"}) {
    auto module=test_value(Qwen4ZeKernel::load(*ctx,argv[1],name));
    const auto& info=module.kernel.info();
    test_require(info.subgroup_size==8 && !info.spill_bytes,"pooled planner resources");
  }
  Qwen4Config c;
  c.hidden=c.expert_width=256;c.experts=experts;c.experts_used=used;
  auto fill=[&](uint32_t layer,std::span<const uint32_t> ids,std::span<uint8_t> out)->Status {
    for (auto e:ids)
      for (uint32_t p=0;p<3;++p) {
        const auto size=p==2?dn:gu;
        std::fill_n(out.data(),size,weight(layer,e,p));
        out=out.subspan(size);
      }
    return {};
  };
  auto place=[&](uint32_t layer,std::span<const uint32_t> ids,std::span<ExpertTarget> targets)->Status {
    for (size_t j=0;j<ids.size();++j) {
      size_t offset=0;
      for (auto v:targets[j]) {
        std::fill_n(static_cast<uint8_t*>(v.iov_base),v.iov_len,weight(layer,ids[j],uint32_t(offset/gu)));
        offset+=v.iov_len;
      }
    }
    return {};
  };
  ExpertCachePolicy policy;
  policy.eviction_idle_seconds=0;
  policy.memory_reserve_mib=0;
  policy.pool_min_slots=1;
  for (const bool direct:{false,true}) {
    Fixture f{*ctx,{},{},{},{},{},{},{},{},{}};
    f.cache=test_value(ExpertCache::create(*ctx,argv[1],c,layers,slots,fill,policy,
                                           direct?ExpertCache::Place(place):ExpertCache::Place{}));
    test_require(f.cache->pooled() && f.cache->list_bound()==experts && f.cache->plane_slots()==2*slots,
                 "two pools of two layers");
    for (uint32_t l=0;l<layers;++l) {
      f.routes[l]=buffer(*ctx,64);f.counts[l]=buffer(*ctx,experts*16);f.starts[l]=buffer(*ctx,experts*8);
      f.order[l]=buffer(*ctx,experts*8*8);f.plan[l]=buffer(*ctx,ExpertCache::plan_bytes);
      for (auto* batch:{&f.decode[l],&f.verify[l],&f.prompt[l]})
        *batch=std::make_unique<ZeBatch>(test_value(ZeBatch::create(*ctx,4,true)));
      test_ok(f.cache->record(*f.decode[l],l,*f.routes[l],1));
      test_ok(f.cache->record(*f.verify[l],l,*f.routes[l],2));
      test_ok(f.cache->record(*f.prompt[l],l,*f.counts[l],0,f.plan[l].get()));
      test_ok(f.cache->split(*f.prompt[l],*f.counts[l],*f.starts[l],*f.order[l],8,f.plan[l].get()));
      for (auto* batch:{&f.decode[l],&f.verify[l],&f.prompt[l]}) test_ok((*batch)->prepare());
    }
    auto rule=test_value(ExpertRule::create(layers,experts,slots,{.half_life=16,.pools=2,.keep_shares=true}));
    std::mt19937 random(direct?11u:7u);
    const auto pick=[&](std::array<uint32_t,used>& row,uint32_t layer,uint32_t step) {
      // A small, slowly moving set of experts, so that there are hits, and each layer its own.
      const uint32_t base=(step/40+layer*3)%experts;
      row[0]=(base+random()%6)%experts;
      do row[1]=(base+random()%9)%experts; while (row[1]==row[0]);
    };
    for (uint32_t step=0;step<240;++step) {
      const uint32_t kind=random()%4;  // half decoded steps, one verify, one prompt piece
      const uint32_t rows=kind==2?2:kind==3?(2u<<(random()%3)):1;
      for (uint32_t l=0;l<layers;++l) {
        std::array<uint16_t,experts> picked{};
        std::array<uint32_t,used> row;
        std::array<uint32_t,4*used> routes{};
        for (uint32_t t=0;t<rows;++t) {
          pick(row,l,step);
          for (uint32_t k=0;k<used;++k) { ++picked[row[k]]; if (kind!=3) routes[t*2*used+k]=row[k]; }
        }
        const uint64_t before=f.cache->reads().experts;
        if (kind==3) {
          auto* counts=f.counts[l]->data<uint32_t>();
          std::fill_n(counts,4*experts,0u);
          for (uint32_t e=0;e<experts;++e) {
            counts[e]=picked[e];
            f.starts[l]->data<uint32_t>()[e]=8*e;
            f.order[l]->data<uint32_t>()[8*e]=100+e;
          }
          test_ok(f.prompt[l]->run());
        } else {
          std::ranges::copy(routes,f.routes[l]->data<uint32_t>());
          test_ok((kind==2?f.verify[l]:f.decode[l])->run());
        }
        // A copy: what was cached before this step.
        const std::vector<int64_t> held(rule.owners(l).begin(),rule.owners(l).end());
        const uint32_t misses=rule.step(l,picked,kind!=3,rows);
        test_require(f.cache->reads().experts-before==misses,"the pooled planner read other experts than the rule");
        compare(f,rule,l,step);
        if (kind==3) {
          // Overflow stays in the first half; a cached expert's list moves to the second half at its own
          // number, with its slot's distance from that number in the length's upper half.
          const auto owners=rule.owners(l);
          const auto* counts=f.counts[l]->data<uint32_t>();
          for (uint32_t e=0;e<experts;++e) {
            const auto at=std::ranges::find(owners,int64_t(l*experts+e));
            const bool cached=picked[e] && at!=owners.end();
            const uint32_t slot=cached?uint32_t(at-owners.begin()):0;
            test_require(counts[e]==(cached?0u:picked[e]),"wrong overflow list");
            const uint32_t length=cached?uint32_t(picked[e])|((slot-e)<<16):0u;
            test_require(counts[experts+e]==length,"wrong cached length");
            const bool hit=cached && std::ranges::find(held,int64_t(l*experts+e))!=held.end();
            test_require(counts[2*experts+e]==(hit?length:0u) && counts[3*experts+e]==(cached && !hit?length:0u),
                         "hits and loading lists not told apart");
            if (cached) test_require(f.starts[l]->data<uint32_t>()[experts+e]==8*e &&
                                     f.order[l]->data<uint32_t>()[8*(experts+e)]==100+e,"wrong cached list");
          }
        }
        if (kind==2) {
          // A verify pass gathers its routed experts into scratch, by expert.
          const auto scratch=f.cache->planes(l,false);
          for (uint32_t e=0;e<experts;++e) if (picked[e]) {
            uint8_t last=0;
            test_ok(ctx->copy(&last,scratch.down->data<uint8_t>()+(e+1)*dn-1,1));
            test_require(last==weight(l,e,2),"a verify pass gathered other weights");
          }
        }
      }
      if (step%40==39) check_weights(f,rule);
    }
    shrink(*ctx,argv[1],c,fill,policy,direct?ExpertCache::Place(place):ExpertCache::Place{});
  }
}

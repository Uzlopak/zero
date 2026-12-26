#include "runner/expert_cache.hpp"
#include "core/test_support.hpp"
#include <algorithm>
#include <array>
#include <atomic>
#include <chrono>
#include <cstdio>
#include <fstream>
#include <functional>
#include <semaphore>
#include <thread>
#include <unistd.h>
using namespace zero;
namespace {
// The monitor, not the next request, drops an idle cache.
[[nodiscard]] bool settles(const ExpertCache& cache,uint64_t resident) {
  const auto loads=cache.load_metrics();
  for (int i=0;i<500 && loads->loaded!=resident;++i) std::this_thread::sleep_for(std::chrono::milliseconds(10));
  return loads->loaded==resident;
}
}
int main(int argc,char** argv) {
  test_require(argc==2,"expected kernel directory");
  auto ctx=test_value(ZeContext::create());
  const auto rank=test_value(Qwen4ZeKernel::load(*ctx,argv[1],"vision_expert_rank"));
  const auto& rank_info=rank.kernel.info();
  test_require(rank_info.registers==128 && rank_info.subgroup_size==8 && !rank_info.spill_bytes &&
               !rank_info.private_bytes && !rank_info.local_bytes,"visual cache rank kernel resources");
  for (const char* name:{"expert_plan","expert_fill","expert_lists"}) {
    auto module=test_value(Qwen4ZeKernel::load(*ctx,argv[1],name));
    const auto& info=module.kernel.info();
    test_require(info.registers==128 && info.subgroup_size==8 && !info.spill_bytes,"expert kernel resources");
  }
  Qwen4Config c;
  c.hidden=c.expert_width=256;c.experts=16;c.experts_used=2;
  constexpr size_t gu=256*136,dn=256*144;
  std::vector<uint32_t> reads;
  bool fail=false;
  auto fill=[&](uint32_t layer,std::span<const uint32_t> ids,std::span<uint8_t> out)->Status {
    if (fail) return failure("failed read",ErrorCode::io);
    for (auto e:ids) {
      reads.push_back(layer*16+e);
      for (uint32_t i=0;i<3;i++) {
        const auto size=i==2?dn:gu;
        std::fill_n(out.data(),size,layer*64+3*e+i);
        out=out.subspan(size);
      }
    }
    return {};
  };
  test_require(!ExpertCache::startup_bytes(c,2,1) && !ExpertCache::startup_bytes(c,2,17),"bad cache size accepted");
  test_require(test_value(ExpertCache::startup_bytes(c,2,3))==test_value(ExpertCache::startup_bytes(c,2,16)),
               "startup admission depends on unused slots");
  const auto saved=test_value(ExpertCache::startup_bytes(c,2,3))-test_value(ExpertCache::startup_bytes(c,2,3,true));
  test_require(saved==c.experts*(2*gu+dn),"direct placement reserved staging");
  // Real projection sizes exercise virtual growth across multiple physical pages.
  Qwen4Config big=c;
  big.hidden=2048;big.expert_width=512;big.experts=128;big.experts_used=8;
  auto big_fill=[&](uint32_t,std::span<const uint32_t> requested,std::span<uint8_t> out)->Status {
    if (fail) return failure("failed read",ErrorCode::io);
    for (auto e:requested) {
      constexpr size_t bytes=4096*416;
      std::fill_n(out.data(),bytes,e+1);
      out=out.subspan(bytes);
    }
    return {};
  };
  using namespace std::chrono_literals;
  std::atomic<int> seconds=0;
  std::atomic<uint64_t> free_bytes=8ull<<30;
  std::binary_semaphore checked(0);
  ExpertCachePolicy policy;
  test_require(policy.eviction_idle_seconds==0,"wrong default idle timeout");
  test_require(policy.memory_reserve_mib==2048,"wrong default memory reserve");
  policy.memory_reserve_mib=4096;
  policy.eviction_idle_seconds=15;
  policy.now=[&]{return std::chrono::steady_clock::time_point{}+std::chrono::seconds(seconds.load());};
  policy.available=[&]()->Result<uint64_t>{
    if (seconds==48) checked.release();
    return free_bytes.load();
  };
  auto growing=test_value(ExpertCache::create(*ctx,argv[1],big,1,128,big_fill,policy));
  const auto metrics=growing->load_metrics();
  const size_t initial=growing->committed_bytes();
  test_require(initial<=6u<<20,"allocated the maximum at startup");
  auto ids=test_value(ZeBuffer::create(*ctx,64));
  auto grow=test_value(ZeBatch::create(*ctx,2,true));
  test_ok(growing->record(grow,0,ids,1));
  test_ok(grow.prepare());
  for (unsigned i=0;i<8;i++) ids.data<uint32_t>()[i]=i;
  fail=true;
  test_require(!grow.run() && growing->committed_bytes()==initial,"failed read grew cache");
  test_require(metrics->loaded==0 && metrics->cache_loads==0,"failed read counted as an expert load");
  fail=false;
  test_ok(grow.run());
  const size_t first=growing->committed_bytes();
  test_require(first>=13u<<20 && first<=19u<<20,"wrong initial demand backing");
  test_ok(grow.run());
  test_require(first==growing->committed_bytes() && growing->reads().requests==1,"hit grew cache");
  test_require(metrics->loaded==8 && metrics->cache_loads==8,"hit counted as an expert load");
  for (unsigned i=0;i<8;i++) ids.data<uint32_t>()[i]=8+i;
  test_ok(grow.run(true));
  test_require(growing->committed_bytes()>=26u<<20 && growing->committed_bytes()<=32u<<20,
               "miss failed to grow cache");
  const auto grown=growing->planes(0,true);
  for (unsigned slot:{0u,7u,8u,15u}) {
    uint8_t sample=0;
    test_ok(ctx->copy(&sample,grown.down->data<uint8_t>()+(slot+1)*4096*144-1,1));
    test_require(sample==slot+1,"paged contents lost across growth");
  }
  const auto full=growing->committed_bytes();
  seconds=14;
  test_ok(grow.run());
  test_require(growing->reads().requests==2,"premature idle eviction");
  seconds=29;
  test_require(settles(*growing,0),"idle monitor kept experts");
  test_ok(grow.run());
  test_require(growing->reads().requests==3 && growing->committed_bytes()==first,"idle pages or stale owners retained");
  test_require(metrics->loaded==8 && metrics->cache_loads==24,"idle eviction and reload accounting");
  for (unsigned i=0;i<8;i++) ids.data<uint32_t>()[i]=i;
  test_ok(grow.run());
  test_require(growing->committed_bytes()==full,"cache failed to regrow");
  free_bytes=3ull<<30;
  seconds=31;
  test_ok(grow.run(true));
  test_require(growing->committed_bytes()==first,"low memory did not shrink backing");
  test_require(metrics->loaded==8,"pressure eviction retained discarded slots");
  for (unsigned i=0;i<8;i++) ids.data<uint32_t>()[i]=8+i;
  test_ok(grow.run());
  test_require(growing->committed_bytes()==first,"pressure allowed immediate regrowth");
  free_bytes=4608ull<<20;
  seconds=32;
  for (unsigned i=0;i<8;i++) ids.data<uint32_t>()[i]=i;
  test_ok(grow.run());
  test_require(growing->committed_bytes()==first,"regrew within recovery margin");
  free_bytes=8ull<<30;
  seconds=33;
  for (unsigned i=0;i<8;i++) ids.data<uint32_t>()[i]=8+i;
  test_ok(grow.run());
  test_require(growing->committed_bytes()==full,"memory recovery failed");
  seconds=48;
  test_require(checked.try_acquire_for(5s) && growing->committed_bytes()==initial,
               "idle monitor failed to release memory without another request");
  test_require(metrics->loaded==0,"idle monitor retained loaded experts");
  const auto before=growing->reads().requests;
  test_ok(grow.run());
  test_require(growing->reads().requests==before+1 && growing->committed_bytes()==first,
               "replay used discarded expert weights");
  ExpertCachePolicy disabled;
  disabled.eviction_idle_seconds=0;
  disabled.memory_reserve_mib=0;
  disabled.available=[]()->Result<uint64_t>{return failure("disabled reserve queried memory");};
  disabled.now=policy.now;
  for (bool direct:{false,true}) {
    ExpertCache::Place place;
    if (direct) place=[&](uint32_t layer,std::span<const uint32_t> requested,std::span<ExpertTarget> targets)->Status {
      for (size_t j=0;j<requested.size();++j) {
        auto id=requested[j];
        reads.push_back(layer*16+id);
        size_t offset=0;
        for (auto v:targets[j]) {
          std::fill_n(static_cast<uint8_t*>(v.iov_base),v.iov_len,uint8_t(layer*64+3*id+offset/gu));
          if (fail) return failure("partial write");
          offset+=v.iov_len;
        }
        test_require(offset==2*gu+dn,"incomplete target");
      }
      return {};
    };
    auto cache=test_value(ExpertCache::create(*ctx,argv[1],c,2,3,fill,disabled,place));
    test_require(cache->direct()==direct,"unexpected placement mode");
    auto routes=test_value(ZeBuffer::create(*ctx,64));
    auto counts=test_value(ZeBuffer::create(*ctx,256));  // 16 experts, four arrays (expert_lists)
    auto starts=test_value(ZeBuffer::create(*ctx,128));
    auto order=test_value(ZeBuffer::create(*ctx,128*8));
    for (uint32_t i=0;i<16;++i) {
      starts.data<uint32_t>()[i]=8*i;
      order.data<uint32_t>()[8*i]=i;
    }
    auto batch=test_value(ZeBatch::create(*ctx,8,true));
    for (uint32_t i=0;i<2;++i) test_ok(cache->record(batch,i,routes,1));
    test_ok(batch.prepare());
    auto check=[&](uint32_t layer,uint32_t e,uint32_t slot,bool scalar) {
      auto planes=cache->planes(layer,scalar);
      uint8_t expected=uint8_t(layer*64+3*e);
      for (const auto* p:{planes.gate,planes.up,planes.down}) {
        std::vector<uint8_t> data(p==planes.down?dn:gu);
        test_ok(ctx->copy(data.data(),p->data<uint8_t>()+slot*data.size(),data.size()));
        test_require(std::ranges::all_of(data,[&](auto v){return v==expected;}),"wrong cached expert");
        ++expected;
      }
    };
    auto run=[&](uint32_t a,uint32_t b,std::vector<uint32_t> expected) {
      routes.data<uint32_t>()[0]=a;routes.data<uint32_t>()[1]=b;reads.clear();
      test_ok(batch.run());
      test_require(reads==expected,"incorrect misses");
      std::array<uint32_t,2> slots;
      test_ok(ctx->copy(slots.data(),cache->slots().mapped(),sizeof(slots)));
      // Slot IDs are scratch. The last layer alone owns this remap after execution.
      check(1,a,slots[0],true);check(1,b,slots[1],true);
    };
    run(0,7,{0,7,16,23});
    seconds+=86400;
    run(7,0,{});run(7,9,{9,25});run(7,11,{11,27});
    const auto totals=cache->load_metrics();
    test_require(totals->loaded==6 && totals->cache_loads==8,"replacement or multi-layer accounting");
    routes.data<uint32_t>()[0]=2;fail=true;
    test_require(!batch.run(),"read error lost");fail=false;
    test_require(totals->loaded==(direct?0u:6u) && totals->cache_loads==8,"failed placement accounting");
    if (direct) run(7,11,{7,11,23,27});
    run(2,11,{2,18});
    auto prompt=test_value(ZeBatch::create(*ctx,4,true));
    auto saved_plan=test_value(ZeBuffer::create(*ctx,ExpertCache::plan_bytes));
    test_ok(cache->record(prompt,0,counts,0,&saved_plan));
    test_ok(cache->split(prompt,counts,starts,order,8,&saved_plan));
    test_ok(prompt.prepare());
    std::fill_n(counts.data<uint32_t>(),16,1);
    counts.data<uint32_t>()[15]=8;
    const auto prior=cache->reads().experts;
    test_ok(prompt.run());
    test_require(totals->loaded==6 && totals->cache_loads==prior+13,"overflow counted as persistent");
    uint32_t overflow=0;
    for (uint32_t e=0;e<16;e++) if (counts.data<uint32_t>()[e]) {
      check(0,e,e,false);
      ++overflow;
    }
    test_require(overflow==13,"wrong overflow count");
    for (uint32_t s=0;s<3;s++) {
      auto e=order.data<uint32_t>()[8*(16+s)];
      test_require(e<16 && !counts.data<uint32_t>()[e] && starts.data<uint32_t>()[16+s]==8*e &&
                   counts.data<uint32_t>()[16+s]==(e==15?8u:1u),"wrong remapped list");
      // The three slots held their experts already: the hits list repeats them and the loading list is empty.
      test_require(counts.data<uint32_t>()[32+s]==counts.data<uint32_t>()[16+s] && !counts.data<uint32_t>()[48+s],
                   "a cached expert listed as loading");
      test_require(saved_plan.data<uint32_t>()[e]==s+1,"missing slot mapping for activity");
      check(0,e,s,true);
    }
    auto verify=test_value(ZeBatch::create(*ctx,4,true));
    test_ok(cache->record(verify,1,routes,2));
    test_ok(verify.prepare());
    std::ranges::copy(std::array{1u,11u,0xffffffffu,0u,11u,5u,0u,0u},routes.data<uint32_t>());
    reads.clear();test_ok(verify.run(true));
    test_require(reads==std::vector<uint32_t>{17,21},"verify misses");
    for (unsigned i:{1u,5u,11u}) check(1,i,i,false);
    std::ranges::copy(std::array{1u,2u,0u,0u,3u,4u,0u,0u},routes.data<uint32_t>());
    test_ok(verify.run());
    for (unsigned i:{1u,2u,3u,4u}) check(1,i,i,false);

    // A one-row packed pass can omit the overflow projections even on a cold
    // cache with only enough slots for the selected experts.
    auto minimal=test_value(ExpertCache::create(*ctx,argv[1],c,1,c.experts_used,fill,disabled,place));
    auto single=test_value(ZeBatch::create(*ctx,4,true));
    test_ok(minimal->record(single,0,counts,0));
    test_ok(minimal->split(single,counts,starts,order,8));
    test_ok(single.prepare());
    std::array<uint32_t,2> held{UINT32_MAX,UINT32_MAX};
    for (uint32_t other:{11u,7u,7u}) {
      auto* lists=counts.data<uint32_t>();
      std::fill_n(lists,16,0u);
      lists[2]=lists[other]=1;
      test_ok(single.run());
      test_require(std::all_of(lists,lists+16,[](auto x){return !x;}) && lists[16]==1 && lists[17]==1,
                   "single row overflowed minimum expert cache");
      const auto* slots=order.data<uint32_t>()+16*8;
      test_require((slots[0]==2 && slots[8]==other) || (slots[0]==other && slots[8]==2),
                   "single row lost a cached route");
      // Cached lists again by whether the slot held that expert before this row.
      for (uint32_t s=0;s<2;++s) {
        const uint32_t e=slots[8*s];
        const bool hit=e==held[0] || e==held[1];
        test_require(lists[32+s]==(hit?1u:0u) && lists[48+s]==(hit?0u:1u),"hits and loading lists not told apart");
      }
      held={slots[0],slots[8]};
    }
    // Rank the most recent row first, breaking ties by frequency. Even with
    // two slots the earlier active expert must still reach overflow scratch.
    auto scores=test_value(ZeBuffer::create(*ctx,16*4));
    auto visual=test_value(ZeBatch::create(*ctx,5,true));
    test_ok(visual.add("vision_expert_rank",rank.kernel,{16,1,1},{8,1,1},
        {counts,order,scores,ZeArg::u32(8),ZeArg::u32(1)}));
    test_ok(minimal->record(visual,0,scores,0));
    test_ok(minimal->split(visual,counts,starts,order,8));
    test_ok(visual.prepare());
    auto* lengths=counts.data<uint32_t>();
    std::fill_n(lengths,16,0u);
    lengths[0]=4;lengths[9]=2;lengths[15]=1;
    auto* entries=order.data<uint32_t>();
    std::ranges::copy(std::array{0u,2u,4u,6u},entries);
    entries[9*8]=3;entries[9*8+1]=14;entries[15*8]=15;
    test_ok(visual.run());
    const auto* priority=scores.data<uint32_t>();
    test_require(priority[1]==0 && priority[9]>priority[15] && priority[15]>priority[0],
                 "incorrect visual expert priorities");
    test_require(lengths[0]==4 && !lengths[9] && !lengths[15] && lengths[16]+lengths[17]==3,
                 "priority changed list lengths or displaced the latest row");
  }
  // The planner keeps what was used most over the last calls, not merely last: a score halves in 16 calls, a
  // decoded step adds one, and a prompt piece adds the share of its rows that picked the expert.
  {
    auto steps=test_value(ExpertCache::create(*ctx,argv[1],c,1,3,fill,disabled));
    auto pieces=test_value(ExpertCache::create(*ctx,argv[1],c,1,3,fill,disabled));
    auto routes=test_value(ZeBuffer::create(*ctx,64));
    auto counts=test_value(ZeBuffer::create(*ctx,256));  // 16 experts, four arrays (expert_lists)
    auto step=test_value(ZeBatch::create(*ctx,4,true));
    auto step_after=test_value(ZeBatch::create(*ctx,4,true));
    auto piece=test_value(ZeBatch::create(*ctx,4,true));
    test_ok(steps->record(step,0,routes,1));
    test_ok(pieces->record(step_after,0,routes,1));
    test_ok(pieces->record(piece,0,counts,0));
    test_ok(step.prepare());
    test_ok(step_after.prepare());
    test_ok(piece.prepare());
    const auto decode=[&](ZeBatch& batch,uint32_t a,uint32_t b,std::vector<uint32_t> expected) {
      routes.data<uint32_t>()[0]=a;routes.data<uint32_t>()[1]=b;reads.clear();
      test_ok(batch.run());
      test_require(reads==expected,"the planner evicted the wrong expert");
    };
    decode(step,0,1,{0,1});
    decode(step,0,1,{});
    decode(step,0,1,{});
    decode(step,2,1,{2});  // the free slot
    decode(step,3,1,{3});  // 0 was used longest ago, 2 least
    decode(step,0,1,{});
    // Four rows pick experts 4, 5 and 6 four, three and one time.
    std::fill_n(counts.data<uint32_t>(),16,0u);
    counts.data<uint32_t>()[4]=4;counts.data<uint32_t>()[5]=3;counts.data<uint32_t>()[6]=1;
    reads.clear();test_ok(piece.run());
    test_require(reads==std::vector<uint32_t>{4,5,6},"a prompt piece's misses");
    decode(step_after,3,4,{3});
    decode(step_after,5,4,{});
  }
  // Releasing slots keeps the most used experts, not the low slots: memory pressure and the idle core move
  // them down first. Experts 0..7 land in slots 0..7 and are used once, 8..15 land above and are used thrice.
  for (bool idle:{false,true}) {
    std::atomic<uint64_t> room=8ull<<30;
    ExpertCachePolicy squeeze;
    squeeze.now=policy.now;
    squeeze.available=[&]()->Result<uint64_t>{return room.load();};
    squeeze.eviction_idle_seconds=idle?15:0;
    squeeze.memory_reserve_mib=idle?0:2048;
    squeeze.idle_core_slots=8;
    squeeze.core_idle_seconds=40;
    auto cache=test_value(ExpertCache::create(*ctx,argv[1],big,1,128,big_fill,squeeze));
    auto picks=test_value(ZeBuffer::create(*ctx,64));
    auto row=test_value(ZeBatch::create(*ctx,2,true));
    test_ok(cache->record(row,0,picks,1));
    test_ok(row.prepare());
    const auto use=[&](uint32_t first,uint64_t reads_more) {
      for (uint32_t j=0;j<8;++j) picks.data<uint32_t>()[j]=first+j;
      const auto before=cache->reads().experts;
      test_ok(row.run());
      test_require(cache->reads().experts==before+reads_more,"releasing slots dropped the used experts");
      std::array<uint32_t,8> slots;
      test_ok(ctx->copy(slots.data(),cache->slots().mapped(),sizeof slots));
      const auto planes=cache->planes(0,true);
      for (uint32_t j=0;j<8;++j)
        for (const auto [plane,size]:{std::pair{planes.gate,size_t(4096*136)},std::pair{planes.up,size_t(4096*136)},
                                      std::pair{planes.down,size_t(4096*144)}}) {
          uint8_t last=0;
          test_ok(ctx->copy(&last,plane->data<uint8_t>()+(slots[j]+1)*size-1,1));
          test_require(last==first+j+1,"a slot holds another expert's weights");
        }
    };
    use(0,8);
    use(8,8);
    use(8,0);
    use(8,0);
    const auto whole=cache->committed_bytes();
    if (idle) { seconds+=20; test_require(settles(*cache,8),"idle monitor did not shrink the cache to its core"); }
    else { room=1ull<<30; seconds+=2; }
    use(8,0);
    test_require(cache->committed_bytes()<whole,"released no memory");
    if (idle) {
      seconds+=50;
      test_require(settles(*cache,0),"idle monitor kept the core past its timeout");
      use(8,8);  // past the core's timeout nothing is left
    }
  }
  // A request that arrives during an idle drop ends it at its next step, and what is still mapped stays cached.
  // With a core the drop's first step copies an expert down, without one it releases a mapping.
  for (const uint32_t core:{0u,8u}) {
    std::function<void()> arrive;
    std::atomic<bool> arrived=false;
    std::binary_semaphore served(0);
    ExpertCachePolicy slow;
    slow.now=policy.now;
    slow.eviction_idle_seconds=15;
    slow.memory_reserve_mib=0;
    slow.idle_core_slots=core;
    slow.dropping=[&]{ if (!arrived.exchange(true)) arrive(); };
    auto cache=test_value(ExpertCache::create(*ctx,argv[1],big,1,128,big_fill,slow));
    auto picks=test_value(ZeBuffer::create(*ctx,64));
    auto row=test_value(ZeBatch::create(*ctx,2,true));
    test_ok(cache->record(row,0,picks,1));
    test_ok(row.prepare());
    const auto use=[&](uint32_t first) {
      for (uint32_t j=0;j<8;++j) picks.data<uint32_t>()[j]=first+j;
      const auto before=cache->reads().experts;
      test_ok(row.run());
      std::array<uint32_t,8> slots;
      test_ok(ctx->copy(slots.data(),cache->slots().mapped(),sizeof slots));
      const auto planes=cache->planes(0,true);
      for (uint32_t j=0;j<8;++j) {
        uint8_t last=0;
        test_ok(ctx->copy(&last,planes.down->data<uint8_t>()+(slots[j]+1)*size_t(4096*144)-1,1));
        test_require(last==first+j+1,"a slot holds another expert's weights");
      }
      return cache->reads().experts-before;
    };
    for (const uint32_t first:{0u,8u,16u,24u,32u,40u,40u,40u}) use(first);
    const auto whole=cache->committed_bytes();
    uint64_t reread=0;
    std::jthread request;
    arrive=[&]{
      request=std::jthread([&]{ reread=use(0); served.release(); });
      while (!cache->request_waiting()) std::this_thread::yield();
    };
    seconds+=20;
    test_require(served.try_acquire_for(5s),"the idle drop took no steps");
    // Without a core nothing below the released mapping is lost, with one only the copy's destination, the
    // slot of expert 0.
    test_require(reread==(core?1u:0u),"a request lost experts the drop had not reached");
    if (core) test_require(use(40)==0,"the drop lost the expert it moved");
    for (const uint32_t first:{8u,16u,24u,32u,40u}) use(first);
    test_require(cache->committed_bytes()==whole,"the cache did not regrow");
  }
  // The experts held are listed in a file, when the cache ends and while it rests, and a new cache loads them again.
  {
    constexpr size_t gu_big=4096*136,dn_big=4096*144;
    const std::string list="/tmp/zero-resident-test-"+std::to_string(::getpid());
    (void)std::remove(list.c_str());
    ExpertCachePolicy keeping;
    keeping.now=policy.now;
    keeping.eviction_idle_seconds=0;
    keeping.memory_reserve_mib=0;
    keeping.resident_path=list;
    auto picks=test_value(ZeBuffer::create(*ctx,64));
    // Runs one row on experts `first` to first+7 and checks their weights; returns how many were read.
    const auto use=[&](ExpertCache& cache,ZeBatch& row,uint32_t first) {
      for (uint32_t j=0;j<8;++j) picks.data<uint32_t>()[j]=first+j;
      const auto before=cache.reads().experts;
      test_ok(row.run());
      std::array<uint32_t,8> slots;
      test_ok(ctx->copy(slots.data(),cache.slots().mapped(),sizeof slots));
      const auto planes=cache.planes(0,true);
      for (uint32_t j=0;j<8;++j) {
        uint8_t ends[2]{};
        test_ok(ctx->copy(ends,planes.gate->data<uint8_t>()+slots[j]*size_t(gu_big),1));
        test_ok(ctx->copy(ends+1,planes.down->data<uint8_t>()+(slots[j]+1)*size_t(dn_big)-1,1));
        test_require(ends[0]==first+j+1 && ends[1]==first+j+1,"a slot holds another expert's weights");
      }
      return cache.reads().experts-before;
    };
    const auto recorded=[&](ExpertCache& cache) {
      auto row=test_value(ZeBatch::create(*ctx,2,true));
      test_ok(cache.record(row,0,picks,1));
      test_ok(row.prepare());
      return row;
    };
    {
      auto cache=test_value(ExpertCache::create(*ctx,argv[1],big,1,128,big_fill,keeping));
      auto row=recorded(*cache);
      (void)use(*cache,row,0);
      for (int i=0;i<4;++i) (void)use(*cache,row,8);  // the better score
    }
    test_require(std::ifstream(list).good(),"the ending cache listed nothing");
    {
      auto cache=test_value(ExpertCache::create(*ctx,argv[1],big,1,128,big_fill,keeping));
      test_ok(cache->restore());
      test_require(cache->load_metrics()->loaded==16 && !cache->reads().experts,"the listed experts were not loaded");
      auto row=recorded(*cache);
      test_require(!use(*cache,row,0) && !use(*cache,row,8),"a loaded expert was read again");
      // At rest the list is written without the cache ending.
      (void)std::remove(list.c_str());
      seconds+=6;
      for (int i=0;i<500 && !std::ifstream(list).good();++i) std::this_thread::sleep_for(std::chrono::milliseconds(10));
      test_require(std::ifstream(list).good(),"the resting cache listed nothing");
    }
    // A smaller cache takes the experts with the better scores.
    {
      auto cache=test_value(ExpertCache::create(*ctx,argv[1],big,1,8,big_fill,keeping));
      test_ok(cache->restore());
      test_require(cache->load_metrics()->loaded==8,"a smaller cache loaded the wrong number");
      auto row=recorded(*cache);
      test_require(!use(*cache,row,8),"a smaller cache did not take the better experts");
    }
    // A list for another shape of model, or a broken one, is left alone.
    for (const char* text:{"zero-experts 1 3 128\n0 0 1\n","zero-experts 1 1 128\n0 200 1\n","nonsense"}) {
      std::ofstream(list)<<text;
      auto cache=test_value(ExpertCache::create(*ctx,argv[1],big,1,128,big_fill,keeping));
      test_ok(cache->restore());
      test_require(!cache->load_metrics()->loaded,"an unusable list was loaded");
    }
    (void)std::remove(list.c_str());
  }
  // One row's routes come apart into those already cached and those being loaded, for the two expert passes.
  auto routed=test_value(ExpertCache::create(*ctx,argv[1],big,1,128,big_fill));
  auto picks=test_value(ZeBuffer::create(*ctx,64));
  auto row=test_value(ZeBatch::create(*ctx,2,true));
  test_ok(routed->record(row,0,picks,1));
  test_ok(row.prepare());
  const auto pass=[&](uint32_t first,uint32_t fresh) {
    // Routes below `first` pick experts not seen before, from `fresh` on; the rest keep theirs.
    for (uint32_t j=0;j<first;++j) picks.data<uint32_t>()[j]=fresh+j;
    test_ok(row.run());
    std::array<uint32_t,3*ExpertCache::route_words> words{};
    test_ok(ctx->copy(words.data(),routed->slots().mapped(),sizeof words));
    for (uint32_t j=0;j<8;++j) {
      const uint32_t slot=words[j],cached=words[ExpertCache::route_words+j],missed=words[2*ExpertCache::route_words+j];
      const bool miss=j<first;
      test_require(slot<128,"a route has no slot");
      test_require(cached==(miss?~0u:slot) && missed==(miss?slot:~0u),"a route is in the wrong expert pass");
    }
  };
  pass(8,0);
  pass(0,0);
  pass(3,40);
}

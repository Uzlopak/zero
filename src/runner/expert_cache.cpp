#include "runner/expert_cache.hpp"
#include <algorithm>

namespace zero {
namespace {
// Owners by slot, then each expert's score, 256 words for each layer that shares the slots. The plan holds
// slots, staging offsets, the compact miss list and its length (see expert_plan).
constexpr size_t state_bytes=512*4,mail_bytes=258*4,slots_bytes=3*ExpertCache::route_words*4;
static_assert(ExpertCache::route_words==16);  // the most experts a row uses, and expert_plan's list length
}
Result<uint64_t> ExpertCache::startup_bytes(const Qwen4Config& c,uint32_t layers,uint32_t capacity,bool direct) {
  if (!layers || !c.experts_used || c.experts_used>16 || c.experts>256 ||
      capacity<c.experts_used || capacity>c.experts)
    return failure("Qwen4: expert cache must hold between "+std::to_string(c.experts_used)+" and "+
                   std::to_string(c.experts)+" experts per layer");
  const uint64_t blocks=uint64_t(c.hidden)*c.expert_width/256;
  if (!blocks || c.hidden%256 || c.expert_width%256 || blocks>UINT32_MAX/416/c.experts)
    return failure("Qwen4: unsupported expert cache geometry",ErrorCode::unsupported);
  // Allow up to one 2 MiB binding page per projection. Later mappings
  // check available memory at the point of growth.
  const uint64_t record=blocks*(2*136+144);
  const uint64_t per_layer=(6u<<20)+state_bytes;
  const uint64_t fixed=(direct?1:2)*c.experts*record+plan_bytes+mail_bytes+slots_bytes+4;
  if (layers>(UINT64_MAX-fixed)/per_layer) return failure("Qwen4: expert cache size overflow");
  return per_layer*layers+fixed;
}

Result<std::unique_ptr<ExpertCache>> ExpertCache::create(ZeContext& ctx,const std::string& dir,
    const Qwen4Config& c,uint32_t layers,uint32_t capacity,Fill fill,ExpertCachePolicy policy,Place place) {
  ZERO_CHECK(startup_bytes(c,layers,capacity,bool(place)));
  if (!fill) return failure("Qwen4: missing expert reader");
  const size_t blocks=size_t(c.hidden)*c.expert_width/256;
  // A pool's planes stay below 4 GiB, which the expert kernels address.
  const uint32_t members=(layers+1)/2;
  const bool pooled=capacity>=policy.pool_min_slots && layers>=2 && members<=expert_pool_members &&
                    uint64_t(members)*capacity*blocks*144<(4ull<<30);
  ZERO_ASSIGN(lookup,Qwen4ZeKernel::load(ctx,dir,pooled?"expert_pool_plan":"expert_plan"));
  ZERO_ASSIGN(copy,Qwen4ZeKernel::load(ctx,dir,"expert_fill"));
  ZERO_ASSIGN(lists,Qwen4ZeKernel::load(ctx,dir,"expert_lists"));
  auto cache=std::unique_ptr<ExpertCache>(new ExpertCache(ctx,std::move(lookup),std::move(copy),std::move(lists)));
  cache->n_=c.experts;
  cache->used_=c.experts_used;
  cache->capacity_=capacity;
  cache->layers_=layers;
  cache->pooled_=pooled;
  cache->fill_=std::move(fill);
  cache->place_=std::move(place);
  if (cache->direct()) cache->targets_.resize(c.experts);
  auto allocate=[&](ZeBuffer& out,size_t bytes,ZeMemory memory=ZeMemory::device_unfilled)->Status {
    ZERO_ASSIGN(buffer,ZeBuffer::create(ctx,bytes,memory,memory==ZeMemory::host?4096:64));
    out=std::move(buffer);
    return {};
  };
  cache->gu_=uint32_t(blocks*136);
  cache->dn_=uint32_t(blocks*144);
  cache->stores_.resize(pooled?2:layers);
  for (uint32_t i=0;i<cache->stores_.size();++i) {
    auto& store=cache->stores_[i];
    if (pooled) store.members=(layers+1-i)/2;
    ZERO_CHECK(cache->allocate_planes(store,store.members*capacity,false));
    ZERO_CHECK(allocate(store.state,store.members*state_bytes,ZeMemory::device));
  }
  ZERO_CHECK(cache->allocate_planes(cache->scratch_,c.experts,true));
  if (!cache->direct()) ZERO_CHECK(allocate(cache->staging_,blocks*416*c.experts,ZeMemory::host));
  ZERO_CHECK(allocate(cache->mail_,mail_bytes,ZeMemory::shared));
  ZERO_CHECK(allocate(cache->plan_,plan_bytes));
  ZERO_CHECK(allocate(cache->slots_,slots_bytes));
  ZERO_CHECK(allocate(cache->hit_,4));
  ZERO_CHECK(cache->monitor(std::move(policy)));
  return cache;
}

size_t ExpertCache::Store::committed() const {
  return backing[0]->committed()+backing[1]->committed()+backing[2]->committed();
}

size_t ExpertCache::committed_bytes() const {
  std::lock_guard lock(mutex_);
  return mapped_bytes();
}

size_t ExpertCache::mapped_bytes() const {
  size_t total=0;
  for (const auto& store:stores_) total+=store.committed();
  return total;
}

size_t ExpertCache::device_bytes() const {
  return committed_bytes()+size_t(layers_)*state_bytes+scratch_.gate.size()+scratch_.up.size()+
         scratch_.down.size()+plan_.size()+slots_.size()+hit_.size();
}

Result<std::vector<int64_t>> ExpertCache::owners(uint32_t layer) {
  if (layer>=layers_) return failure("Qwen4: expert layer out of range");
  const auto& s=store(layer);
  std::vector<uint32_t> codes(slots_in(s,capacity_));
  ZERO_CHECK(ctx_.copy(codes.data(),s.state.mapped(),codes.size()*sizeof(uint32_t)));
  std::vector<int64_t> out(codes.size(),-1);
  const auto stores=uint32_t(stores_.size());
  for (size_t i=0;i<codes.size();++i) {
    if (!codes[i] || codes[i]==UINT32_MAX) continue;
    const uint32_t member=(codes[i]-1)/256,expert=(codes[i]-1)%256;
    out[i]=int64_t(member*stores+layer%stores)*n_+expert;
  }
  return out;
}

uint32_t ExpertCache::requested_slots() const {
  const auto* mail=mail_.data<uint32_t>();
  uint32_t highest=0;
  for (uint32_t j=0;j<std::min(n_,mail[1]);++j) highest=std::max(highest,mail[2+j]>>16);
  return highest;
}

bool ExpertCache::needs_growth(uint32_t i) const {
  const auto& pages=store(i).backing;
  const size_t count=requested_slots();
  return count*gu_>pages[0]->committed() || count*gu_>pages[1]->committed() || count*dn_>pages[2]->committed();
}

Status ExpertCache::service(uint32_t i) {
  const auto* mail=mail_.data<uint32_t>();
  const size_t count=requested_slots();
  if (mail[0]!=i || !mail[1] || mail[1]>n_ || count>slots_in(store(i),limit_))
    return failure("Qwen4: invalid expert request");
  std::array<uint32_t,256> ids;
  for (uint32_t j=0;j<mail[1];++j) ids[j]=mail[2+j]&0xffffu;
  if (!direct()) ZERO_CHECK(fill_(i,{ids.data(),mail[1]},{staging_.data<uint8_t>(),staging_.size()}));
  // The batch drains and defers this callback only if mapping is necessary.
  if (needs_growth(i)) {
    std::lock_guard lock(mutex_);
    auto& pages=store(i).backing;
    ZERO_CHECK(pages[0]->commit_unfilled(count*gu_));
    ZERO_CHECK(pages[1]->commit_unfilled(count*gu_));
    ZERO_CHECK(pages[2]->commit_unfilled(count*dn_));
  }
  if (direct()) {
    auto result=place(i,{ids.data(),mail[1]});
    if (!result) {
      // The abort jump skips every consumer. A short preadv can overwrite
      // any victim, so discard ownership before the next submitted planner.
      std::lock_guard lock(mutex_);
      for (auto& other:stores_) invalidate(other,0);
      return result;
    }
  }
  ++requests_;
  loads_->cache_loads.fetch_add(mail[1],std::memory_order_relaxed);
  // expert_plan fills empty slots in ascending order. The highest one-based
  // destination extends that prefix, while overflow has destination zero.
  auto& loaded=store(i).loaded;
  if (count>loaded) {
    loads_->loaded.fetch_add(count-loaded,std::memory_order_relaxed);
    loaded=uint32_t(count);
  }
  return {};
}

ExpertPlanes ExpertCache::planes(uint32_t layer,bool scalar) const {
  const auto& p=scalar && layer<layers_?store(layer):scratch_;
  return {&p.gate,&p.up,&p.down};
}

Status ExpertCache::split(ZeBatch& batch,const ZeBuffer& counts,const ZeBuffer& starts,
                          const ZeBuffer& order,uint32_t rows,const ZeBuffer* saved_plan) {
  const auto& plan=saved_plan?*saved_plan:plan_;
  if (!rows || plan.size()<plan_bytes || counts.size()<n_*16 || starts.size()<n_*8 || order.size()<size_t(n_)*8*rows)
    return failure("Qwen4: undersized expert list buffers");
  return batch.add("expert_lists",lists_.kernel,{1,1,1},{256,1,1},
                   {plan,counts,starts,order,ZeArg::u32(n_),ZeArg::u32(rows),ZeArg::u32(pooled_)});
}

Status ExpertCache::record(ZeBatch& batch,uint32_t i,const ZeBuffer& input,uint32_t rows,const ZeBuffer* saved_plan,
                           std::function<Status()> during,std::function<Status()> after) {
  const auto& plan=saved_plan?*saved_plan:plan_;
  if (i>=layers_ || plan.size()<plan_bytes || input.size()<(rows?size_t(rows)*used_*8:n_*4))
    return failure("Qwen4: invalid expert route buffer or layer");
  const auto& l=store(i);
  const uint32_t member=i/uint32_t(stores_.size());
  ZERO_CHECK(batch.use(*this));
  const auto u=[](uint32_t x){return ZeArg::u32(x);};
  if (pooled_)
    ZERO_CHECK(batch.add("expert_pool_plan",lookup_.kernel,{1,1,1},{256,1,1},
        {input,l.state,plan,slots_,hit_,mail_,u(i),u(n_),u(used_),u(slots_in(l,capacity_)),u(rows),u(member),
         u(l.members)}));
  else
    ZERO_CHECK(batch.add("expert_plan",lookup_.kernel,{1,1,1},{256,1,1},
        {input,l.state,plan,slots_,hit_,mail_,u(i),u(n_),u(used_),u(capacity_),u(rows)}));
  ZERO_CHECK(batch.on_miss(hit_,[this,i]{return service(i);},[this,i]{return needs_growth(i);},std::move(during)));
  // With direct writes, decode and packed prefill only publish owners.
  // Verification must additionally gather active slots into logical scratch.
  const bool publish=direct() && rows<=1;
  ZERO_CHECK(batch.add("expert_fill",copy_.kernel,{publish?1u:32u,rows==1?used_:n_,1},{128,1,1},
      {direct()?l.gate:staging_,ZeArg(l.gate).reads(0),ZeArg(l.up).reads(0),ZeArg(l.down).reads(0),
       ZeArg(scratch_.gate).reads(0),ZeArg(scratch_.up).reads(0),ZeArg(scratch_.down).reads(0),
       plan,l.state,u(publish?0:gu_/16),u(publish?0:dn_/16),u(rows<=1?1u:direct()?2u:0u),u(member*256)}));
  return after?batch.if_missed(hit_,std::move(after)):Status{};
}
}

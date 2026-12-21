#include "bench/agent_inspect.hpp"
#include "runner/ze.hpp"
#include "serve/runner_model.hpp"
#include <format>
#include <iostream>
#include <set>

namespace zero {
Result<CacheInspection> CacheInspection::bind(serve::ServeEngine& engine,bool streamed) {
  CacheInspection out;
  out.streamed=streamed;
  auto it=engine.info.find("max_expert_cache_slots_per_layer");
  if(!streamed && (it==engine.info.end() || it->second!="0" || !engine.expert_loads || engine.expert_loads->cache_loads))
    return failure("replay requires resident experts");
  for(size_t i=0;i<=engine.sequences.size();++i) {
    auto* model=dynamic_cast<serve::RunnerModel<Qwen4Ze>*>(i?engine.sequences[i-1].get():engine.model.get());
    if(!model || !model->runner_) return failure("replay requires a Qwen4 runner");
    auto* runner=model->runner_.get();
    if(!streamed && engine.expert_loads->loaded!=uint64_t(runner->layers_)*runner->c_.experts)
      return failure("some experts are missing");
    out.runners.push_back(runner);
  }
  ZERO_CHECK(out.resident());
  return out;
}
Status CacheInspection::limit_prefill(serve::ServeEngine& engine,size_t chunk,
    std::span<std::vector<agent::PrefillSpan>> events,bool slices_only) {
  using Model=serve::RunnerModel<Qwen4Ze>;
  if (!events.empty() && events.size()!=engine.sequences.size()+1) return failure("wrong slot count");
  for (size_t i=0;i<=engine.sequences.size();++i) {
    auto& owner=i?engine.sequences[i-1]:engine.model;
    auto* model=dynamic_cast<Model*>(owner.get());
    if (!model || !chunk || chunk>model->prefill_chunk()) return failure("invalid replay prefill chunk");
    owner=std::make_unique<agent::PrefillProbe<Model>>(std::move(*model),chunk,events.empty()?nullptr:&events[i],slices_only);
  }
  return {};
}
Status CacheInspection::prompt_state(size_t slot,std::iostream& stream,bool compare) const {
  if (slot>=runners.size()) return failure("invalid state inspection slot");
  auto& r=*runners[slot];
  if (r.bound_prefix_ || r.options_.draft || !r.position()) return failure("expected private text state");
  std::vector<char> bytes(1<<20),expected(bytes.size());
  for (const auto& [name,buffer]:r.weights_->states()) {
    const auto rows=r.state_rows(name,buffer->size());
    const auto size=rows.row?qwen4_state_range(rows,0,r.position(),buffer->size()).bytes:buffer->size();
    for (size_t offset=0;offset<size;) {
      const auto count=std::min(bytes.size(),size-offset);
      ZERO_CHECK(r.context_->copy(bytes.data(),buffer->data<char>()+offset,count));
      if (compare) {
        if (!stream.read(expected.data(),std::streamsize(count)) ||
            !std::equal(bytes.data(),bytes.data()+count,expected.data())) return failure("cold state mismatch in "+name);
      } else if (!stream.write(bytes.data(),std::streamsize(count))) return failure("cannot write prompt state");
      offset+=count;
    }
  }
  if (compare && stream.peek()!=std::char_traits<char>::eof()) return failure("extra saved state bytes");
  return {};
}
void CacheInspection::index_layout() const {
  if (!runners.empty()) runners.front()->registry_->index_layout(runners.front()->checkpoint_layout_);
}
void CacheInspection::enable_device_kv_copy() const {
  for (auto* runner:runners) runner->device_kv_copy_=true;
}
void CacheInspection::force_shared_kv() const {
  for (auto* runner:runners) runner->options_.share_kv=KvSharing::always;
}
Status CacheInspection::resident() const {
  for(const auto* r:runners) if(r->profiling_) return failure("profiling invalidated the run");
  if (streamed) return {};
  for(const auto* r:runners) if(r->options_.max_expert_cache || !r->expert_cache_file().empty() ||
      r->profiling_ || r->expert_reads().requests || r->expert_reads().experts)
    return failure("profiling or expert I/O invalidated the run");
  return {};
}
Status CacheInspection::flush_disk() const {
  for (auto* runner:runners) ZERO_CHECK(runner->flush_disk_cache());
  return {};
}
Result<std::span<const float>> CacheInspection::logits(size_t slot) const {
  if(slot>=runners.size()) return failure("invalid diagnostic slot");
  return runners[slot]->logits();
}
void CacheInspection::measure_peak() const {
  if (!runners.empty() && runners.front()->pool_) runners.front()->pool_->measure_peak();
}

Status CacheInspection::rank_checkpoints(serve::EvictionPolicy policy,double token_ms) const {
  if (runners.empty() || !runners.front()->pool_) return failure("eviction comparison needs a shared pool");
  runners.front()->pool_->rank(policy,token_ms);
  return {};
}

Status CacheInspection::memory(std::ostream& out) const {
  std::set<const Checkpoint*> entries;
  std::set<const Segment*> segments,pinned;
  uint64_t logical=0,unique=0,pin=0,committed=0,reserved=0,pages=0,metadata=0;
  uint64_t kv_pages=0,spare=0,device=0,bound=0,mixed=0;
  for(const auto* r:runners) {
    {
      std::lock_guard lock(r->spare_->mutex);
      spare+=r->spare_->block.size();
    }
    std::set<const ZeBuffer*> kv;
    for(const auto& [name,buffer]:r->weights_->states())
      if(name.ends_with(".keys") || name.ends_with(".values")) kv.insert(buffer);
    for(const auto& item:r->weights_->paged_) {
      const auto page=item.memory->page_size();
      committed+=item.memory->committed();
      reserved+=((item.memory->buffer().size()+page-1)/page)*page;
      pages+=item.memory->committed()/item.memory->page_size();
      if(kv.contains(&item.memory->buffer())) kv_pages+=item.memory->committed()/page;
    }
    for(const auto& entry:r->checkpoints_.entries()) {
      logical+=entry->bytes();
      if(!entries.insert(entry.get()).second) continue;
      if (!entry->segments.empty() && entry->segments.front()->device) ++mixed;
      metadata+=sizeof(Checkpoint)+entry->tokens.capacity()*sizeof(uint32_t)+
          entry->segments.capacity()*sizeof(std::shared_ptr<Segment>)+entry->whole.capacity()*sizeof(HostBytes);
      for(const auto& block:entry->whole) unique+=block.size();
      for(const auto& segment:entry->segments) segments.insert(segment.get());
    }
    for(const auto& s:r->live_) {
      segments.insert(s.get());pinned.insert(s.get());
    }
    if (r->bound_prefix_) {
      segments.insert(r->bound_prefix_.get());
      pinned.insert(r->bound_prefix_.get());
      ++bound;
    }
  }
  std::set<const KvPrefix*> roots;
  using Blocks=std::set<std::weak_ptr<const uint8_t>,std::owner_less<>>;
  Blocks host,live;
  for(const auto* segment:segments) {
    metadata+=sizeof(Segment)+segment->rows.capacity()*sizeof(HostBytes);
    if (segment->device && roots.insert(segment->device.get()).second) device+=segment->device_bytes;
    for(const auto& b:segment->rows) {
      if(host.insert(b.backing_owner()).second) unique+=b.backing_size();
      if(pinned.contains(segment) && live.insert(b.backing_owner()).second) pin+=b.backing_size();
    }
  }
  const auto* pool=runners.empty()?nullptr:runners.front()->pool_.get();
  const auto use=pool?pool->usage():CheckpointBudget::Usage{};
  if (pool) out<<std::format(R"({{"kind":"cache_peak","retained_bytes":{}}})",pool->peak_bytes())<<'\n';
  if (pool) {
    const auto stats=pool->eviction_stats();
    out<<std::format(R"({{"kind":"eviction_stats","decisions":{},"freed_bytes":{},"elapsed_ms":{}}})",
                     stats.decisions,stats.freed,stats.elapsed_ms)<<'\n';
  }
  if (pool && (use.realized!=unique+device || spare || use.realized+use.pending+use.reserved>runners.front()->options_.checkpoints.bytes))
    return failure("pooled checkpoint accounting differs from retained storage");
  if(pin>unique || committed>reserved) return failure("inconsistent checkpoint accounting");
  out<<std::format(R"({{"kind":"cache","logical_bytes":{},"unique_host_bytes":{},"live_pinned_host_bytes":{},"checkpoint_metadata_bytes":{},"paged_state_reserved_bytes":{},"paged_state_committed_bytes":{},"state_pages":{},"kv_pages":{},"spare_bytes":{},"pool_realized_bytes":{},"pool_reserved_bytes":{},"pool_pending_bytes":{},"shared_kv_bytes":{},"shared_kv_slots":{},"mixed_checkpoints":{},"host_checkpoints":{}}})",
                    logical,unique,pin,metadata,reserved,committed,pages,kv_pages,spare,use.realized,use.reserved,use.pending,
                    device,bound,mixed,entries.size()-mixed)<<'\n';
  return {};
}
}

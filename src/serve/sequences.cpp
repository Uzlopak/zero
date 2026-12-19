#include "core/cache_trace.hpp"
#include "serve/sequences.hpp"
#include "serve/prefill_flight.hpp"
#include "serve/json.hpp"
#include <algorithm>
#include <format>

namespace zero::serve {
SequenceSlots::SequenceSlots(ServeModel& first,std::span<const std::unique_ptr<ServeModel>> others,uint32_t context,
    std::function<bool(int32_t)> stop,PromptCache cache,MessageStarts starts,uint32_t draft_rows,ResumePolicy routing,
    std::optional<ResumeTiming> timing)
    :scheduler_(draft_rows),routing_(routing),timing_(routing==ResumePolicy::estimated_time?timing:std::nullopt) {
  if(routing_==ResumePolicy::estimated_time && !timing_) routing_=ResumePolicy::token_match;
  const auto add=[&](ServeModel& model) {
    auto slot=std::make_unique<Slot>(model,scheduler_,timing_);
    auto file=cache;
    if (!file.file.empty()&&!slots_.empty()) file.file+=".slot"+std::to_string(slots_.size());
    slot->session=std::make_unique<Session>(slot->model,context,stop,std::move(file),starts);
    slots_.push_back(std::move(slot));
  };
  add(first);for (const auto& model:others)add(*model);
  if (cache.share_prefill && !others.empty() && cache.file.empty() && !first.draft_width()) {
    const auto group=first.prefill_group();
    if (group && std::ranges::all_of(others,[&](const auto& m){return !m->draft_width() && m->prefill_group()==group;}))
      wait_limit_ms_=cache.prefill_wait_ms;
  }
  if(routing_!=ResumePolicy::token_match) candidates_.reserve(3*slots_.size());
}
SequenceSlots::Lease SequenceSlots::acquire(std::span<const uint32_t> prompt, const std::string& id,
                                            const std::function<void(size_t)>& queued,const VisionIdentity* image) {
  auto admitted=acquire_while(prompt,id,queued,image,{});
  return std::move(*admitted);
}
std::optional<SequenceSlots::Lease> SequenceSlots::acquire_while(std::span<const uint32_t> prompt,
    const std::string& id,const std::function<void(size_t)>& queued,const VisionIdentity* image,
    const std::function<bool()>& wanted) {
  auto* trace=CacheTrace::current;
  if(trace) trace->ready=CacheTrace::Clock::now();
  SharedCheckpointProbe shared(prompt);  // Readers must outlive the lock.
  std::unique_lock lock(mutex_);
  bool eligible=wait_limit_ms_ && !image && prompt.size()>PrefillFlight::minimum &&
                prompt.size()<=PrefillFlight::maximum && !id.empty();
  if (eligible) for (const auto& slot:slots_) if (!slot->busy) {
    if (!slot->session->can_share_prefill() || slot->session->prefix_match(prompt)>=PrefillFlight::minimum) {
      eligible=false;
      break;
    }
  }
  Waiting request{id,Clock::now(),eligible?prompt:std::span<const uint32_t>{},{},{}};
  const bool immediate=waiting_.empty() && std::ranges::any_of(slots_,[](const auto& slot){return !slot->busy;});
  if (!wait_for_slot(request,lock,queued,wanted)) return {};
  const double queue_ms=immediate && !request.producer?0:
      std::chrono::duration<double,std::milli>(Clock::now()-request.since).count();
  size_t best=slots_.size(),score=0,restore=0;
  bool probe=!image && !prompt.empty() && routing_!=ResumePolicy::token_match;
  // With one destination only restore needs to compare boundaries. Diagnostics
  // also sample admission to measure changes before the scheduler turn.
  if(probe && !trace)
    probe=std::ranges::count_if(slots_,[](const auto& slot){return !slot->busy;})>1;
  auto& candidates=candidates_;
  candidates.clear();
  bool reusable=false;
  for (size_t i=0;i<slots_.size();++i) if (!slots_[i]->busy) {
    const auto pending=image?0:slots_[i]->session->restore_match(prompt);
    const auto match=slots_[i]->session->prefix_match(prompt,image);
    if(pending) probe=false;
    if(probe) {
      const auto view=slots_[i]->session->boundaries(prompt,match,shared);
      if(!view) probe=false;
      else {
        const auto live=view->live;
        reusable=reusable || live || view->local || view->shared;
        candidates.push_back({i,live?ResumeSource::live:ResumeSource::cold,match,live,{},slots_[i]->used});
        if(view->local>live)
          candidates.push_back({i,ResumeSource::local,std::max(match,view->local),view->local,{},slots_[i]->used});
        if(view->shared>std::max(live,view->local))
          candidates.push_back({i,ResumeSource::shared,std::max(match,view->shared),view->shared,{},slots_[i]->used});
      }
    }
    if (best==slots_.size() || pending>restore || (pending==restore &&
        (match>score || (match==score && slots_[i]->used<slots_[best]->used)))) {
      best=i;score=match;restore=pending;
    }
  }
  // The scheduler rechecks the winning slot's alternatives before restore.
  if(probe && (reusable || trace)) {
    if(timing_) for(auto& c:candidates) c.costs=timing_->costs(c.source,c.usable,prompt.size());
    const auto route=choose_resume(candidates,prompt.size(),routing_,timing_?timing_->noise_ms:0);
    if(route && *route) {
      const auto& choice=candidates[(**route).index];
      if(reusable) {
        best=choice.slot;
        score=slots_[best]->session->prefix_match(prompt);
      }
      if(trace) {
        trace->predicted_cached=choice.usable;
        trace->predicted_ms=(**route).estimated_cost;
      }
    }
  }
  slots_[best]->busy=true;slots_[best]->used=++uses_;
  auto& slot = *slots_[best];
  slot.request = id;
  if (eligible && !request.producer && !restore && slot.session->can_share_prefill()) {
    slot.flight=std::make_shared<PrefillFlight>(mutex_,ready_,prompt);
    slot.session->prefill_flight(slot.flight.get());
    for (auto* waiter:waiting_) join_prefill(*waiter);
  }
  slot.total = uint32_t(prompt.size());
  slot.cached = slot.processed = 0;
  slot.start.reset();
  slot.decode.store({}, std::memory_order_relaxed);
  ready_.notify_all();
  if(trace) {trace->slot=best;trace->matched=score;trace->acquired=CacheTrace::Clock::now();}
  return Lease(*this,best,queue_ms);
}
std::optional<SequenceSlots::Lease> SequenceSlots::control(size_t id) {
  const std::lock_guard lock(mutex_);
  if (id>=slots_.size() || slots_[id]->busy) return {};
  auto& slot=*slots_[id];
  slot.busy=true;
  slot.request="slot-control";
  return Lease(*this,id,0);
}
void SequenceSlots::Lease::clear_progress() {
  const std::lock_guard lock(owner_->mutex_);
  auto& slot=*owner_->slots_[index_];
  slot.total=slot.cached=slot.processed=0;
  slot.start.reset();
  slot.decode.store({},std::memory_order_relaxed);
}
SequenceSlots::Lease::~Lease() {
  if (!owner_)return;
  owner_->slots_[index_]->model.inactive();
  const std::lock_guard lock(owner_->mutex_);
  auto& slot=*owner_->slots_[index_];
  if (slot.flight) {
    slot.flight->done=true;
    slot.session->prefill_flight(nullptr);
    slot.flight.reset();
  }
  slot.busy=false;
  owner_->ready_.notify_all();
}
void SequenceSlots::Lease::progress(const Generation& generation, uint32_t processed) {
  const std::lock_guard lock(owner_->mutex_);
  auto& slot = *owner_->slots_[index_];
  slot.cached = generation.cached_tokens;
  slot.processed = processed;
  slot.start = generation.start;
}

std::string SequenceSlots::queue_json() {
  const std::lock_guard lock(mutex_);
  std::string out = "[";
  size_t position = 0;
  const auto now = std::chrono::steady_clock::now();
  for (const auto* waiter:waiting_) {
    if (position) out += ',';
    out += std::format(R"({{"request_id":{},"phase":"queued","position":{},"queue_ms":{:.3f}}})",
                       json_quote(waiter->id), ++position, std::chrono::duration<double, std::milli>(now - waiter->since).count());
  }
  return out + "]";
}

std::string SequenceSlots::slots_json() {
  const std::lock_guard lock(mutex_);
  std::string out = "[";
  for (size_t i = 0; i < slots_.size(); ++i) {
    const auto& slot = *slots_[i];
    const auto [decoded, thinking] = slot.decode.load(std::memory_order_relaxed);
    const char* phase = !slot.busy ? "idle" : !slot.start ? "loading" : !decoded ? "prompt" :
                        thinking ? "thinking" : "answering";
    constexpr const char* starts[] = {"fresh","extended","snapshot","file","reset"};
    if (i) out += ',';
    out += std::format(R"({{"id":{},"is_processing":{},"request_id":{},"phase":"{}","n_ctx":{},)"
                       R"("total":{},"processed":{},"cache":{},"cache_start":{},"n_decoded":{},"context_used":{}}})",
                       i, slot.busy, slot.busy ? json_quote(slot.request) : "null", phase, slot.session->context(),
                       slot.total, slot.processed, slot.cached, slot.start ? json_quote(starts[size_t(*slot.start)]) : "null",
                       decoded, slot.processed + decoded);
  }
  return out + "]";
}

Status SequenceSlots::save() {
  std::unique_lock lock(mutex_);
  ready_.wait(lock,[&]{return std::ranges::none_of(slots_,[](const auto& slot){return slot->busy;});});
  for (const auto& slot:slots_) ZERO_CHECK(slot->session->save());
  return {};
}
CheckpointUse SequenceSlots::checkpoint_use() const {
  CheckpointUse out;
  for (const auto& slot:slots_) {
    const auto use=slot->model.checkpoint_use();
    out.count+=use.count;
    if (use.pooled_bytes) out.bytes=*use.pooled_bytes;
    else out.bytes+=use.bytes;
  }
  return out;
}
}

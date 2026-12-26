#include "runner/cache_trace.hpp"
#include "serve/sequences.hpp"
#include "serve/prefill_flight.hpp"
#include <algorithm>

namespace zero::serve {
Result<SequenceSlots::Lease> SequenceSlots::acquire(std::span<const uint32_t> prompt, const std::string& id,
    const std::function<void(size_t)>& queued,const VisionIdentity* image,std::string_view session_id) {
  ZERO_ASSIGN(admitted,acquire_while(prompt,id,queued,image,{},session_id));
  if (!admitted) return failure("unexpected admission cancellation",ErrorCode::internal);
  return std::move(*admitted);
}
Result<std::optional<SequenceSlots::Lease>> SequenceSlots::acquire_while(std::span<const uint32_t> prompt,
    const std::string& id,const std::function<void(size_t)>& queued,const VisionIdentity* image,
    const std::function<bool()>& wanted,std::string_view session_id) {
  auto* trace=CacheTrace::current;
  if(trace) trace->ready=CacheTrace::Clock::now();
  std::optional<SharedCheckpointProbe> shared;  // Readers must outlive the lock.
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
  size_t best=0,score=0,restore=0;
  std::vector<bool> tried_trim;
  bool waited=false,reclaimed=false;
  std::optional<GrowthTrace> prediction;
  auto route=[&] {
    shared.emplace(prompt);
    best=slots_.size();
    score=restore=0;
    bool probe=!image && !prompt.empty() && routing_!=ResumePolicy::token_match;
    // With one destination only restore needs to compare boundaries. Diagnostics
    // also sample admission to measure changes before the scheduler turn.
    if(probe && !trace)
      probe=std::ranges::count_if(slots_,[](const auto& slot){return !slot->busy;})>1;
    auto& candidates=candidates_;
    candidates.clear();
    bool reusable=false,preferred=false;
    for (size_t i=0;i<slots_.size();++i) if (!slots_[i]->busy) {
      const auto pending=image?0:slots_[i]->session->restore_match(prompt);
      const auto match=slots_[i]->session->prefix_match(prompt,image);
      const bool same=!image && !pending && slots_[i]->session->continues(session_id,match,prompt.size());
      if(pending) probe=false;
      if(probe) {
        const auto view=slots_[i]->session->boundaries(prompt,match,*shared);
        if(!view) probe=false;
        else {
          const auto live=view->live;
          reusable=reusable || live || view->local || view->shared;
          candidates.push_back({i,live?ResumeSource::live:ResumeSource::cold,match,live,{},slots_[i]->used});
          candidates.back().same_session=same;
          if(view->local>live)
            candidates.push_back({i,ResumeSource::local,std::max(match,view->local),view->local,{},slots_[i]->used});
          if(view->shared>std::max(live,view->local))
            candidates.push_back({i,ResumeSource::shared,std::max(match,view->shared),view->shared,{},slots_[i]->used});
        }
      }
      if (best==slots_.size() || pending>restore || (pending==restore &&
          (match>score || (match==score && (same!=preferred?same:slots_[i]->used<slots_[best]->used))))) {
        best=i;score=match;restore=pending;preferred=same;
      }
    }
    // The scheduler rechecks the winning slot's alternatives before restore.
    if(probe && (reusable || trace)) {
      if(timing_) for(auto& c:candidates) c.costs=timing_->costs(c.source,c.usable,prompt.size());
      const auto chosen=choose_resume(candidates,prompt.size(),routing_,timing_?timing_->noise_ms:0);
      if(chosen && *chosen) {
        const auto& choice=candidates[(**chosen).index];
        if(reusable) {
          best=choice.slot;
          score=slots_[best]->session->prefix_match(prompt);
        }
        if(trace) {
          trace->predicted_cached=choice.usable;
          trace->predicted_ms=(**chosen).estimated_cost;
        }
      }
    }
  };
  auto admit=[&]()->Result<bool> {
    for (;;) {
      route();
      if (best==slots_.size()) return false;
      if (!growth_window_ || prompt.empty()) return true;
      // The preferred slot may need new pages while an idle peer has
      // already mapped them. Only probe alternatives under pressure.
      size_t shortage=SIZE_MAX;
      bool temporary=false;
      for (size_t offset=0;offset<slots_.size();++offset) {
        const auto i=(best+offset)%slots_.size();
        auto& slot=*slots_[i];
        if (slot.busy || (offset && restore && !slot.session->restore_match(prompt))) continue;
        ZERO_ASSIGN(forecast,slot.model.predict_growth(prompt));
        if (!forecast) return true;
        const auto& horizon=growth_window_==1?forecast->step:forecast->window;
        ZERO_ASSIGN(decision,ledger_.reserve(i,horizon.bytes));
        if (!decision.claim) {
          shortage=std::min(shortage,decision.shortfall);
          temporary|=decision.availability==GrowthReservations::Availability::temporarily_blocked;
          continue;
        }
        if (i!=best) {
          best=i;
          score=slot.session->prefix_match(prompt,image);
          restore=image?0:slot.session->restore_match(prompt);
          if (trace) {trace->predicted_cached.reset();trace->predicted_ms.reset();}
        }
        auto& claim=slot.claim.emplace(std::move(*decision.claim));
        claim.end=horizon.end;
        claim.window=growth_window_;
        claim.boundary=forecast->shared_rows;
        claim.drafts=slot.model.draft_width();
        slot.model.bind_growth(&claim);
        forecast->admitted=horizon.bytes;
        prediction=std::move(forecast);
        return true;
      }
      // Only after every destination fails, borrow an idle slot exclusively.
      // Driver calls run on the scheduler without holding the admission lock.
      // Remember only visited slots. Busy owners may finish while we wait.
      if (tried_trim.empty()) tried_trim.resize(slots_.size());
      size_t i=0;
      while (i<slots_.size() && (slots_[i]->busy || tried_trim[i])) ++i;
      if (i<slots_.size()) {
        tried_trim[i]=true;
        auto& idle=*slots_[i];
        idle.busy=true;
        idle.request="slot-control";
        lock.unlock();
        shared.reset();
        auto trimmed=idle.model.trim_idle();
        lock.lock();
        idle.busy=false;
        ready_.notify_all();
        if (!trimmed) return std::unexpected(trimmed.error());
        reclaimed=false;
        continue;
      }
      // Drop probe pins outside the mutex before reclaiming one optional
      // entry. Preserve FIFO position and re-route after every eviction.
      lock.unlock();
      shared.reset();
      const bool evicted=!reclaimed && slots_.front()->model.reclaim_growth();
      lock.lock();
      if (evicted) continue;
      if (!reclaimed) { reclaimed=true;continue; }
      if (!temporary)
        return failure("sequence admission short by "+std::to_string(shortage)+" bytes",ErrorCode::unsupported);
      return false;
    }
  };
  ZERO_ASSIGN(accepted,wait_for_slot(request,lock,[&](size_t n){waited=true;queued(n);},wanted,admit));
  if (!accepted) return std::nullopt;
  const double queue_ms=waited?std::chrono::duration<double,std::milli>(Clock::now()-request.since).count():0;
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
  if(trace) {
    trace->slot=best;trace->matched=score;trace->acquired=CacheTrace::Clock::now();
    // The slot is now exclusive. A diagnostic registry lookup may become
    // the last owner of a GPU allocation, so release the queue lock first.
    lock.unlock();
    trace->growth=std::move(prediction);
    trace->growth_error=false;
    if (!trace->growth && !image && !prompt.empty()) {
      auto forecast=slot.model.predict_growth(prompt);
      if (forecast) trace->growth=std::move(*forecast);
      else trace->growth_error=true;
    }
  }
  return Lease(*this,best,queue_ms);
}
}

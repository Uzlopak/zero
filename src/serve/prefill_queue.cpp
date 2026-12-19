#include "serve/prefill_flight.hpp"
#include "serve/sequences.hpp"
#include "serve/waiting_prefix.hpp"
#include "core/cache_trace.hpp"
#include <algorithm>

namespace zero::serve {
void SequenceSlots::join_prefill(Waiting& request) {
  if (request.tokens.empty() || request.producer) return;
  // All slots in this queue have the same validated registry. Ignore a
  // producer once the GPU has been asked to pass the requested boundary.
  const Slot* earliest=nullptr;
  size_t target=0;
  for (const auto& slot:slots_) {
    const auto& flight=slot->flight;
    if (!flight || flight->done || (earliest && earliest->used<=slot->used)) continue;
    const auto limit=flight->target?flight->target:flight->tokens.size()-1;
    const WaitingPrefixPrompt pair[]={{slot->request,flight->tokens,{},limit},
                                      {request.id,request.tokens,{}}};
    const auto match=waiting_prefix_producer(pair,request.id,PrefillFlight::minimum);
    if (!match || !*match) continue;
    const size_t n=(**match).usable_tokens;
    if (flight->target?n!=flight->target:n<=flight->issued) continue;
    earliest=slot.get();
    target=n;
  }
  if (!earliest) return;
  request.producer=earliest->flight;
  request.producer->target=target;
  // Arc cold prefill includes the first batch setup. Count time already
  // spent in FIFO against the bound and never retry a timed-out promise.
  request.deadline=request.since+std::chrono::milliseconds(std::min(wait_limit_ms_,300+target*3));
}

bool SequenceSlots::wait_for_slot(Waiting& request,std::unique_lock<std::mutex>& lock,
    const std::function<void(size_t)>& queued,const std::function<bool()>& wanted) {
  const auto available=[&]{return std::ranges::any_of(slots_,[](const auto& slot){return !slot->busy;});};
  join_prefill(request);
  if (!request.producer && waiting_.empty() && available()) return true;
  waiting_.push_back(&request);
  const auto withdraw=[&] {
    const auto& flight=request.producer;
    if (flight && !flight->done && flight->issued<flight->target &&
        std::ranges::none_of(waiting_,[&](const auto* other){return other->producer==flight;}))
      flight->target=0;
  };
  const auto position=waiting_.size();
  lock.unlock();
  queued(position);
  lock.lock();
  for (;;) {
    // Client I/O cannot run under the admission mutex.
    if (wanted) {
      lock.unlock();
      const bool live=wanted();
      lock.lock();
      if (!live) {
        std::erase(waiting_,&request);
        withdraw();
        ready_.notify_all();
        return false;
      }
    }
    const auto now=Clock::now();
    if (waiting_.front()==&request && available() &&
        (!request.producer || request.producer->done || now>=request.deadline)) break;
    auto until=wanted?now+std::chrono::milliseconds(50):Clock::time_point::max();
    if (request.producer && !request.producer->done && now<request.deadline)
      until=std::min(until,request.deadline);
    if (until==Clock::time_point::max()) ready_.wait(lock);
    else ready_.wait_until(lock,until);
  }
  waiting_.pop_front();
  if (auto* trace=CacheTrace::current;trace && request.producer)
    trace->waited_for=request.producer->target;
  withdraw();
  return true;
}
}

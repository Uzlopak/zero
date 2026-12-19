#include "serve/scheduler.hpp"
#include <algorithm>

namespace zero::serve {
uint64_t SequenceScheduler::pick() const {
  const auto prefill=std::ranges::find(pending_,Work::prefill,&Pending::work);
  const auto decode=std::ranges::find_if(pending_,[](const Pending& p){return p.work!=Work::prefill;});
  if (prefill!=pending_.end()&&(burst_>=burst_limit_||decode==pending_.end()))return prefill->ticket;
  return decode!=pending_.end()?decode->ticket:next_;
}
SequenceScheduler::Turn::Turn(SequenceScheduler& scheduler,Work work):scheduler_(scheduler) {
  std::unique_lock lock(scheduler_.mutex_);
  ticket_=scheduler_.next_++;
  scheduler_.pending_.push_back({ticket_,work});scheduler_.ready_.notify_all();
  scheduler_.ready_.wait(lock,[&]{return !scheduler_.busy_&&scheduler_.pick()==ticket_;});
  const auto mine=std::ranges::find(scheduler_.pending_,ticket_,&Pending::ticket);
  if (work==Work::step) {
    const auto ready=uint32_t(std::ranges::count(scheduler_.pending_,Work::step,&Pending::work));
    limit_=draft_budget(scheduler_.draft_rows_,ready,scheduler_.draft_turn_++,UINT32_MAX);
  }
  scheduler_.pending_.erase(mine);
  if (work==Work::prefill) {
    // Check at grant time, after any queued decode or release. Joint passes
    // charge one step per sequence, so retain eight steps per 1,024 rows.
    scheduler_.burst_limit_=8;
    if (scheduler_.contended_prefill_ && !scheduler_.active_.empty()) {
      prefill_limit_=scheduler_.contended_prefill_;
      scheduler_.burst_limit_=unsigned(std::clamp<size_t>(prefill_limit_/128,1,8));
    }
  }
  scheduler_.busy_=true;
  scheduler_.burst_=work==Work::prefill?0:std::min(8u,scheduler_.burst_+1);
}
SequenceScheduler::Turn::~Turn() {
  const std::lock_guard lock(scheduler_.mutex_);
  scheduler_.busy_=false;scheduler_.ready_.notify_all();
}
}

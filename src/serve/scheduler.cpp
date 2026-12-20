#include "serve/scheduler.hpp"
#include <algorithm>

namespace zero::serve {
uint64_t SequenceScheduler::pick() const {
  const auto prefill=std::ranges::find(pending_,Work::prefill,&Pending::work);
  const auto decode=std::ranges::find_if(pending_,[](const Pending& p){return p.work!=Work::prefill;});
  if (prefill!=pending_.end()&&(burst_>=burst_limit_||decode==pending_.end()))return prefill->ticket;
  return decode!=pending_.end()?decode->ticket:next_;
}
SequenceScheduler::Turn::Turn(SequenceScheduler& scheduler,Work work,FeedTask* feed):scheduler_(scheduler) {
  std::unique_lock lock(scheduler_.mutex_);
  ticket_=scheduler_.next_++;
  scheduler_.pending_.push_back({ticket_,work,nullptr,feed});scheduler_.ready_.notify_all();
  const auto granted=[&]{return (feed && feed->result) || (!scheduler_.busy_&&scheduler_.pick()==ticket_);};
  scheduler_.ready_.wait(lock,granted);
  // Only yield to a second concurrent request. Leave the scheduler unlocked
  // so its configure/rewind calls can run before it enqueues its feed.
  if (feed && !feed->result && scheduler_.prompts_>1 && scheduler_.active_.empty() &&
      scheduler_.pending_.size()==1) {
    scheduler_.ready_.wait_for(lock,std::chrono::milliseconds(2),[&]{
      return feed->result || !scheduler_.active_.empty() ||
          std::ranges::count(scheduler_.pending_,Work::prefill,&Pending::work)>1;
    });
    scheduler_.ready_.wait(lock,granted);
  }
  if (feed && feed->result) {owns_=false;return;}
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
  if (feed && scheduler_.active_.empty()) scheduler_.pair_feed(lock,*feed);
}
void SequenceScheduler::pair_feed(std::unique_lock<std::mutex>& lock,FeedTask& task) {
  const auto next=std::ranges::find(pending_,Work::prefill,&Pending::work);
  if (next==pending_.end() || !next->feed) return;
  auto* peer=next->feed;
  if (peer->model==task.model || task.model->batch_group()!=peer->model->batch_group()) return;
  // busy_ keeps the peer parked. Its span is valid until we publish its
  // result, even if additional requests grow the pending deque.
  lock.unlock();
  auto done=task.model->feed_pair(*peer->model,task.tokens,peer->tokens);
  lock.lock();
  if (done && !*done) return;
  pending_.erase(std::ranges::find(pending_,peer,&Pending::feed));
  if (done) {
    ++joint_.prefill_batches;
    joint_.prefill_rows+=task.tokens.size()+peer->tokens.size();
    task.result.emplace(task.tokens.size());
    peer->result.emplace(peer->tokens.size());
  } else {
    task.result.emplace(std::unexpected(done.error()));
    peer->result.emplace(std::unexpected(done.error()));
  }
  ready_.notify_all();
}
SequenceScheduler::Turn::~Turn() {
  if (!owns_) return;
  const std::lock_guard lock(scheduler_.mutex_);
  scheduler_.busy_=false;scheduler_.ready_.notify_all();
}
}

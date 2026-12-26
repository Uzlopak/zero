#include "serve/scheduler.hpp"
#include "runner/cache_trace.hpp"
#include <algorithm>
#include <chrono>

namespace zero::serve {
void SequenceScheduler::inactive(ServeModel* model) {
  const std::lock_guard lock(mutex_);std::erase(active_,model);ready_.notify_all();
}
SequenceScheduler::JointStats SequenceScheduler::joint_stats() {const std::lock_guard lock(mutex_);return joint_;}
Result<std::vector<uint32_t>> SequenceScheduler::execute(ModelStep input) {
  if(!input.model||!input.model->batch_group())return failure("a joint step needs a compatible model");
  StepTask task{input,{}};std::unique_lock lock(mutex_);const auto ticket=next_++;
  if(std::ranges::find(active_,input.model)==active_.end())active_.push_back(input.model);
  pending_.push_back({ticket,Work::step,&task});ready_.notify_all();
  ready_.wait(lock,[&]{return task.result.has_value()||(!busy_&&pick()==ticket);});
  if(task.result)return std::move(*task.result);
  busy_=true;
  run_steps(lock,*input.model);
  busy_=false;ready_.notify_all();return std::move(*task.result);
}

void SequenceScheduler::Turn::serve_steps(const void* group) {
  if (auto* trace=CacheTrace::current) ++trace->prefill_yields;
  // Keep the turn exclusive. Only queued sibling steps may use the GPU
  // while this sequence's residuals, norms and partially written KV are live.
  auto& s=scheduler_;
  std::unique_lock lock(s.mutex_);
  const auto waiting=[&] {
    return std::ranges::find_if(s.pending_,[&](const Pending& p) {
      return p.step && p.step->request.model->batch_group()==group;
    });
  };
  while (s.burst_<s.burst_limit_) {
    // Drop the lock so completed workers can emit and enqueue their next
    // step. Otherwise a single joint pass always ends the priority window.
    if (s.burst_) s.ready_.wait_for(lock,std::chrono::microseconds(200),[&]{return waiting()!=s.pending_.end();});
    const auto peer=waiting();
    if (peer==s.pending_.end()) break;
    s.run_steps(lock,*peer->step->request.model);
  }
  s.burst_=0;
}

void SequenceScheduler::run_steps(std::unique_lock<std::mutex>& lock,ServeModel& leader) {
  const auto group=leader.batch_group();
  const auto peers=[&] {
    return std::ranges::count_if(pending_,[&](const Pending& p){return p.step&&p.step->request.model->batch_group()==group;});
  };
  const auto active=[&]{return std::ranges::count_if(active_,[&](const auto* p){return p->batch_group()==group;});};
  // Give ready HTTP threads a bounded chance to return their next token after a completed batch.
  // A lone decoding conversation never waits; prefilling/control work is not counted as a peer.
  if(peers()<active())ready_.wait_for(lock,std::chrono::microseconds(200),[&]{return peers()>=active();});
  std::vector<StepTask*> tasks;
  for(auto it=pending_.begin();it!=pending_.end()&&tasks.size()<8;) {
    if(it->step&&it->step->request.model->batch_group()==group) {tasks.push_back(it->step);it=pending_.erase(it);}
    else ++it;
  }
  std::vector<ModelStep> requests;std::vector<uint32_t> ceilings;
  for(const auto* peer:tasks) {requests.push_back(peer->request);ceilings.push_back(peer->request.drafts?peer->request.maximum:0u);}
  if(tasks.size()>1) {
    const auto shares=share_drafts(std::max<uint32_t>(uint32_t(tasks.size()),draft_rows_?draft_rows_:8),ceilings,draft_turn_++);
    for(size_t i=0;i<requests.size();++i)requests[i].maximum=shares[i];
  }
  burst_=std::min(8u,burst_+uint32_t(tasks.size()));lock.unlock();
  const auto run=[&]()->Result<DecodeBatch> {
    if(tasks.size()>1)return leader.batch(requests);
    auto& r=requests.front();
    if(r.drafts) {
      if(draft_rows_||r.maximum<r.model->draft_width()) {
        const auto cap=draft_rows_?std::min(r.maximum,draft_rows_-1):r.maximum;
        ZERO_ASSIGN(known,r.model->draft(r.token,cap));return DecodeBatch{{std::move(known)}};
      }
      ZERO_ASSIGN(known,r.model->draft(r.token));return DecodeBatch{{std::move(known)}};
    }
    ZERO_ASSIGN(token,r.model->select({&r.token,1}));return DecodeBatch{{{uint32_t(token)}}};
  };
  auto result=run();lock.lock();
  if(result&&result->tokens.size()!=tasks.size())result=failure("invalid joint result count",ErrorCode::internal);
  for(size_t i=0;i<tasks.size();++i) {
    if(result)tasks[i]->result.emplace(std::move(result->tokens[i]));
    else tasks[i]->result.emplace(std::unexpected(result.error()));
  }
  if(result && result->shared && tasks.size()>1){++joint_.batches;joint_.sequences+=tasks.size();}
  ready_.notify_all();
}
}

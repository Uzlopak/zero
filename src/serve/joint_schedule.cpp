#include "serve/scheduler.hpp"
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
  const auto group=input.model->batch_group();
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
  const auto run=[&]()->Result<std::vector<std::vector<uint32_t>>> {
    if(tasks.size()>1)return input.model->batch(requests);
    auto& r=requests.front();
    if(r.drafts) {
      if(draft_rows_||r.maximum<r.model->draft_width()) {
        const auto cap=draft_rows_?std::min(r.maximum,draft_rows_-1):r.maximum;
        ZERO_ASSIGN(known,r.model->draft(r.token,cap));return std::vector<std::vector<uint32_t>>{std::move(known)};
      }
      ZERO_ASSIGN(known,r.model->draft(r.token));return std::vector<std::vector<uint32_t>>{std::move(known)};
    }
    ZERO_ASSIGN(token,r.model->select({&r.token,1}));return std::vector<std::vector<uint32_t>>{{uint32_t(token)}};
  };
  auto result=run();lock.lock();
  if(result&&result->size()!=tasks.size())result=failure("invalid joint result count",ErrorCode::internal);
  for(size_t i=0;i<tasks.size();++i) {
    if(result)tasks[i]->result.emplace(std::move((*result)[i]));
    else tasks[i]->result.emplace(std::unexpected(result.error()));
  }
  if(tasks.size()>1){++joint_.batches;joint_.sequences+=tasks.size();}
  busy_=false;ready_.notify_all();return std::move(*task.result);
}
}

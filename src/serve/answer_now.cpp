#include "serve/answer_now.hpp"

namespace zero::serve {
AnswerNow::Running::~Running() {
  if (!owner_) return;
  const std::lock_guard lock(owner_->mutex_);
  owner_->running_.erase(id_);
}

const std::atomic<bool>* AnswerNow::Running::arm(AnswerNow& owner,std::string id) {
  const std::lock_guard lock(owner.mutex_);
  owner_=&owner;
  id_=std::move(id);
  owner.running_[id_]=&asked_;
  return &asked_;
}

bool AnswerNow::ask(std::string_view id) {
  const std::lock_guard lock(mutex_);
  const auto found=running_.find(id);
  if (found==running_.end()) return false;
  found->second->store(true);
  return true;
}
}

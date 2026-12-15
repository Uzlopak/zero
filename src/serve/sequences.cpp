#include "serve/sequences.hpp"
#include <algorithm>

namespace zero::serve {
SequenceSlots::SequenceSlots(ServeModel& first,std::span<const std::unique_ptr<ServeModel>> others,uint32_t context,
    std::function<bool(int32_t)> stop,PromptCache cache,MessageStarts starts,uint32_t draft_rows):scheduler_(draft_rows) {
  const auto add=[&](ServeModel& model) {
    auto slot=std::make_unique<Slot>(model,scheduler_);
    auto file=cache;
    if (!file.file.empty()&&!slots_.empty()) file.file+=".slot"+std::to_string(slots_.size());
    slot->session=std::make_unique<Session>(slot->model,context,stop,std::move(file),starts);
    slots_.push_back(std::move(slot));
  };
  add(first);for (const auto& model:others)add(*model);
}
SequenceSlots::Lease SequenceSlots::acquire(std::span<const uint32_t> prompt) {
  std::unique_lock lock(mutex_);
  const auto ticket=next_++;
  ready_.wait(lock,[&]{return ticket==serving_&&std::ranges::any_of(slots_,[](const auto& slot){return !slot->busy;});});
  size_t best=slots_.size(),score=0;
  for (size_t i=0;i<slots_.size();++i) if (!slots_[i]->busy) {
    const auto match=slots_[i]->session->prefix_match(prompt);
    if (best==slots_.size()||match>score||(match==score&&slots_[i]->used<slots_[best]->used)) { best=i;score=match; }
  }
  slots_[best]->busy=true;slots_[best]->used=++uses_;
  ++serving_;ready_.notify_all();
  return Lease(*this,best);
}
SequenceSlots::Lease::~Lease() {
  if (!owner_)return;
  owner_->slots_[index_]->model.inactive();
  const std::lock_guard lock(owner_->mutex_);
  owner_->slots_[index_]->busy=false;owner_->ready_.notify_all();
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
    const auto use=slot->model.checkpoint_use();out.count+=use.count;out.bytes+=use.bytes;
  }
  return out;
}
}

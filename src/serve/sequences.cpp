#include "core/cache_trace.hpp"
#include "serve/sequences.hpp"
#include "serve/json.hpp"
#include <algorithm>
#include <format>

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
SequenceSlots::Lease SequenceSlots::acquire(std::span<const uint32_t> prompt, const std::string& id,
                                            const std::function<void(size_t)>& queued,const VisionIdentity* image) {
  auto* trace=CacheTrace::current;
  if(trace) trace->ready=CacheTrace::Clock::now();
  std::unique_lock lock(mutex_);
  double queue_ms = 0;
  const auto available = [&] { return std::ranges::any_of(slots_, [](const auto& slot){return !slot->busy;}); };
  if (!waiting_.empty() || !available()) {
    waiting_.push_back({id, std::chrono::steady_clock::now()});
    const auto position = waiting_.size();
    // Never hold admission or GPU locks across a network write.
    lock.unlock();
    queued(position);
    lock.lock();
    ready_.wait(lock,[&]{return waiting_.front().id == id && available();});
    queue_ms = std::chrono::duration<double, std::milli>(std::chrono::steady_clock::now() - waiting_.front().since).count();
    waiting_.pop_front();
  }
  size_t best=slots_.size(),score=0,restore=0;
  for (size_t i=0;i<slots_.size();++i) if (!slots_[i]->busy) {
    const auto pending=image?0:slots_[i]->session->restore_match(prompt);
    const auto match=slots_[i]->session->prefix_match(prompt,image);
    if (best==slots_.size() || pending>restore || (pending==restore &&
        (match>score || (match==score && slots_[i]->used<slots_[best]->used)))) {
      best=i;score=match;restore=pending;
    }
  }
  slots_[best]->busy=true;slots_[best]->used=++uses_;
  auto& slot = *slots_[best];
  slot.request = id;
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
  owner_->slots_[index_]->busy=false;owner_->ready_.notify_all();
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
  for (const auto& [id, since] : waiting_) {
    if (position) out += ',';
    out += std::format(R"({{"request_id":{},"phase":"queued","position":{},"queue_ms":{:.3f}}})",
                       json_quote(id), ++position, std::chrono::duration<double, std::milli>(now - since).count());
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
    const auto use=slot->model.checkpoint_use();out.count+=use.count;out.bytes+=use.bytes;
  }
  return out;
}
}

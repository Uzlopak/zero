#include "runner/cache_trace.hpp"
#include "core/memory.hpp"
#include "serve/sequences.hpp"
#include "serve/prefill_flight.hpp"
#include "serve/json.hpp"
#include <algorithm>
#include <format>

namespace zero::serve {
SequenceSlots::SequenceSlots(ServeModel& first,std::span<const std::unique_ptr<ServeModel>> others,uint32_t context,
    std::function<bool(int32_t)> stop,PromptCache cache,MessageStarts starts,uint32_t draft_rows,ResumePolicy routing,
    std::optional<ResumeTiming> timing,GrowthReservations::Headroom headroom)
    :scheduler_(draft_rows,others.empty()?0:cache.contended_prefill),routing_(routing),timing_(routing==ResumePolicy::estimated_time?timing:std::nullopt),
     growth_window_(cache.growth_window),
     ledger_(headroom?std::move(headroom):[]()->Result<size_t> {
       ZERO_ASSIGN(free,available_memory());
       return free-std::min(free,minimum_sequence_free_bytes);
     },[this]{ready_.notify_all();}) {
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
  if (slot.claim) {
    slot.model.bind_growth(nullptr);
    slot.claim.reset();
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

std::vector<QueueEntry> SequenceSlots::queue_states() {
  const std::lock_guard lock(mutex_);
  std::vector<QueueEntry> out;
  const auto now = std::chrono::steady_clock::now();
  for (const auto* waiter:waiting_)
    out.push_back({waiter->id, out.size()+1, std::chrono::duration<double, std::milli>(now - waiter->since).count()});
  return out;
}

std::string SequenceSlots::queue_json() {
  std::string out = "[";
  for (const auto& entry:queue_states()) {
    if (entry.position>1) out += ',';
    out += std::format(R"({{"request_id":{},"phase":"queued","position":{},"queue_ms":{:.3f}}})",
                       json_quote(entry.id), entry.position, entry.queue_ms);
  }
  return out + "]";
}

std::vector<SlotState> SequenceSlots::states() {
  const std::lock_guard lock(mutex_);
  std::vector<SlotState> out;
  for (size_t i = 0; i < slots_.size(); ++i) {
    const auto& slot = *slots_[i];
    const auto [decoded, thinking] = slot.decode.load(std::memory_order_relaxed);
    const char* phase = !slot.busy ? "idle" : !slot.start ? "loading" : !decoded ? "prompt" :
                        thinking ? "thinking" : "answering";
    out.push_back({i, slot.busy, slot.busy ? slot.request : std::string{}, phase, slot.session->context(),
                   slot.total, slot.processed, slot.cached, decoded, slot.start});
  }
  return out;
}

std::string SequenceSlots::slots_json() {
  std::string out = "[";
  for (const auto& slot : states()) {
    constexpr const char* starts[] = {"fresh","extended","snapshot","file","reset"};
    if (slot.id) out += ',';
    out += std::format(R"({{"id":{},"is_processing":{},"request_id":{},"phase":"{}","n_ctx":{},)"
                       R"("total":{},"processed":{},"cache":{},"cache_start":{},"n_decoded":{},"context_used":{}}})",
                       slot.id, slot.busy, slot.busy ? json_quote(slot.request) : "null", slot.phase, slot.context,
                       slot.total, slot.processed, slot.cached, slot.start ? json_quote(starts[size_t(*slot.start)]) : "null",
                       slot.decoded, slot.processed + slot.decoded);
  }
  return out + "]";
}

Status SequenceSlots::save() {
  std::unique_lock lock(mutex_);
  ready_.wait(lock,[&]{return std::ranges::none_of(slots_,[](const auto& slot){return slot->busy;});});
  // Reserve the entire set for a consistent save, but keep queue inspection
  // and cancellation available while the file system is busy.
  for (const auto& slot:slots_) {
    slot->busy=true;
    slot->request="slot-control";
  }
  lock.unlock();
  Status result;
  for (const auto& slot:slots_) {
    result=slot->session->save();
    if (!result) break;
  }
  lock.lock();
  for (const auto& slot:slots_) slot->busy=false;
  ready_.notify_all();
  return result;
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

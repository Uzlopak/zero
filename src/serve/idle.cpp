#include "serve/idle.hpp"

#include <iostream>

namespace zero::serve {
// Keep only the public model description and HTTP policy while asleep. Encoder functions and
// active sessions own mapped model files and must go away together with device allocations.
ServeApi::ServeApi(const ServeApi& api,size_t idle_slots):idle_slots_(idle_slots),options_(api.options_) {
  engine_.context=api.engine_.context;
  engine_.vision=api.engine_.vision;
  transcriptions_=api.transcriptions_;
  engine_.fim_tokens=api.engine_.fim_tokens;
  engine_.named_effort=api.engine_.named_effort;
  engine_.model_id=api.engine_.model_id;
  engine_.chat_template=api.engine_.chat_template;
  metrics_.set_info(api.engine_.info);
}

IdleServer::IdleServer(std::unique_ptr<ServeApi> initial,Reload reload,std::chrono::seconds timeout)
    :metadata_(*initial,initial->sequence_count()),live_(std::move(initial)),reload_(std::move(reload)),
     timeout_(timeout),deadline_(Clock::now()+timeout_),worker_([this] {monitor();}) {}

IdleServer::~IdleServer() {
  cancel();
  worker_.join();
  std::unique_lock lock(mutex_);
  changed_.wait(lock,[&] {return !users_;});
}

void IdleServer::cancel() {
  std::lock_guard lock(mutex_);
  stopping_=true;
  if (live_) live_->cancel();
  changed_.notify_all();
}

IdleServer::Use::~Use() {
  std::lock_guard lock(owner.mutex_);
  if (activity) owner.deadline_=Clock::now()+owner.timeout_;
  --owner.users_;
  owner.changed_.notify_all();
}

bool IdleServer::with_live(const std::function<void(ServeApi&)>& work) {
  std::unique_lock lock(mutex_);
  if (!live_ || releasing_) return false;
  ++users_;
  Use use{*this};
  auto* api=live_.get();
  lock.unlock();
  work(*api);
  return true;
}
CacheListing IdleServer::cache_listing() {
  CacheListing out;
  with_live([&](ServeApi& api) {out=api.cache_listing();});
  return out;
}
Status IdleServer::cache_remove(const CachedConversation& row) {
  Status out=failure("the model is released");
  with_live([&](ServeApi& api) {out=api.cache_remove(row);});
  return out;
}
std::string IdleServer::cache_preview(const CachedConversation& row) {
  std::string out="the model is released";
  with_live([&](ServeApi& api) {out=api.cache_preview(row);});
  return out;
}

Status IdleServer::save_cache() {
  std::unique_lock lock(mutex_);
  changed_.wait(lock,[&] {return !releasing_ && !users_;});
  if (!live_) return {};
  ++users_;
  Use use{*this};
  auto* model=live_.get();
  lock.unlock();
  return model->save_cache();
}

void IdleServer::monitor() {
  std::unique_lock lock(mutex_);
  while (!stopping_) {
    changed_.wait(lock,[&] {return stopping_ || (live_ && !users_);});
    if (stopping_) break;
    const auto due=deadline_;
    if (changed_.wait_until(lock,due,[&] {return stopping_ || users_ || due!=deadline_;})) continue;

    // New arrivals can still authenticate and poll metadata during a slow save. A model
    // request arriving before the save finishes can use the existing allocation.
    releasing_=true;
    auto model=std::move(live_);
    lock.unlock();
    const auto saved=model->save_cache();
    const auto log=metadata_.options_.log;
    if (!saved) std::cerr<<"idle sleep deferred, could not save prompt cache: "<<saved.error().message<<'\n';
    lock.lock();
    if (!saved || waiting_ || stopping_) {
      live_=std::move(model);
      deadline_=Clock::now()+timeout_;
      if (stopping_) live_->cancel();
    } else {
      lock.unlock();
      model.reset();
      if (log) log("model released after being idle");
      lock.lock();
    }
    releasing_=false;
    changed_.notify_all();
  }
}

ServeApi* IdleServer::wake() {
  std::unique_lock lock(mutex_);
  if (releasing_) {
    ++waiting_;
    changed_.notify_all();
    changed_.wait(lock,[&] {return stopping_ || !releasing_;});
    --waiting_;
  }
  if (stopping_) return nullptr;
  if (live_) return live_.get();
  if (wake_) {
    // All clients of one attempt see the same failure, even if a later request retries it.
    const auto current=wake_;
    ++waiting_;
    changed_.notify_all();
    changed_.wait(lock,[&] {return stopping_ || current->complete;});
    --waiting_;
    return stopping_ || current->failed ? nullptr : live_.get();
  }
  wake_=std::make_shared<Wake>();
  lock.unlock();
  if (metadata_.options_.log) metadata_.options_.log("reloading the model");
  auto result=reload_();
  if (!result) std::cerr<<"model reload failed: "<<result.error().message<<'\n';
  lock.lock();
  if (!stopping_ && result && *result && (*result)->sequence_count()==sequence_count())
    live_=std::move(*result);
  wake_->failed=!live_;
  wake_->complete=true;
  wake_.reset();
  changed_.notify_all();
  return live_.get();
}

void IdleServer::handle(const HttpCall& call,Responder& out) {
  std::unique_lock lock(mutex_);
  if (stopping_) {
    lock.unlock();
    return ServeApi::reject(out,503,"the server is shutting down");
  }
  ++users_;
  Use use{*this};
  auto* control=live_ ? live_.get() : &metadata_;
  changed_.notify_all();
  lock.unlock();
  AudioUpload upload;
  if (control->handle_control(call,out,upload) || !out.alive()) return;
  use.activity=true;
  auto* api=wake();
  if (!api) return ServeApi::reject(out,503,"model unavailable","model_unavailable");
  if (out.alive()) api->handle_model(call,out,upload);
}
}

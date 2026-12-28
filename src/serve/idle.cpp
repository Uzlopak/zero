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
  if (holds) --owner.holders_;
  --owner.users_;
  owner.changed_.notify_all();
}

bool IdleServer::with_live(const std::function<void(ServeApi&)>& work) {
  std::unique_lock lock(mutex_);
  if (!live_ || releasing_ || exclusive_) return false;
  ++users_;
  ++holders_;
  Use use{*this,false,true};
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
  ++holders_;
  Use use{*this,false,true};
  auto* model=live_.get();
  lock.unlock();
  return model->save_cache();
}

void IdleServer::monitor() {
  std::unique_lock lock(mutex_);
  while (!stopping_) {
    changed_.wait(lock,[&] {return stopping_ || (timeout_.count() && live_ && !users_);});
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

Status IdleServer::exclusive(const std::function<bool()>& wanted,const std::function<bool()>& fits,
                             const std::function<Status()>& work) {
  return turn(wanted,fits,work,false);
}

Status IdleServer::turn(const std::function<bool()>& wanted,const std::function<bool()>& fits,
                        const std::function<Status()>& work,bool sleeping) {
  {
    std::lock_guard lock(mutex_);
    ++users_;
  }
  // Declared before the lock, as it takes the mutex when it ends.
  Use use{*this};
  std::unique_lock lock(mutex_);
  const auto wait=[&](auto ready) {
    // The client's leaving is not announced, so look for it now and then.
    while (!stopping_ && !ready()) {
      changed_.wait_for(lock,std::chrono::milliseconds(200));
      lock.unlock();
      const bool still=wanted();
      lock.lock();
      if (!still) return false;
    }
    return !stopping_;
  };
  if (!wait([&] {return !exclusive_;})) return failure("cancelled");
  if (!sleeping && asleep_) return failure("the server is asleep; POST /wake");
  exclusive_=true;
  struct End {
    IdleServer& owner;
    std::unique_lock<std::mutex>& lock;
    ~End() {
      if (!lock.owns_lock()) lock.lock();
      owner.exclusive_=false;
      owner.changed_.notify_all();
    }
  } end{*this,lock};
  if (!wait([&] {return !holders_ && !releasing_ && !wake_;})) return failure("cancelled");
  if (live_ && !fits()) {
    auto model=std::move(live_);
    lock.unlock();
    if (const auto saved=model->save_cache();!saved) {
      lock.lock();
      live_=std::move(model);
      return failure("could not save the prompt cache before unloading the chat model: "+saved.error().message,saved.error().code);
    }
    model.reset();
    if (metadata_.options_.log)
      metadata_.options_.log(sleeping ? "model released by /sleep" : "model released to make room for an image");
  } else lock.unlock();
  return work();
}

ServeApi* IdleServer::wake(Use& use) {
  std::unique_lock lock(mutex_);
  const auto hold=[&]() -> ServeApi* {
    if (!live_) return nullptr;
    ++holders_;
    use.holds=true;
    return live_.get();
  };
  if (use.holds) return stopping_?nullptr:live_.get();
  // Either can begin while waiting for the other.
  while (!stopping_ && !asleep_ && (exclusive_ || releasing_)) {
    if (releasing_) {
      ++waiting_;
      changed_.notify_all();
      changed_.wait(lock,[&] {return stopping_ || asleep_ || !releasing_;});
      --waiting_;
    } else changed_.wait(lock,[&] {return stopping_ || asleep_ || !exclusive_;});
  }
  if (stopping_ || asleep_) return nullptr;
  if (live_) return hold();
  if (wake_) {
    // All clients of one attempt see the same failure, even if a later request retries it.
    const auto current=wake_;
    ++waiting_;
    changed_.notify_all();
    changed_.wait(lock,[&] {return stopping_ || current->complete;});
    --waiting_;
    if (stopping_ || current->failed) return nullptr;
    if (live_ && !exclusive_ && !releasing_) return hold();
    // A picture took the model before this caller got it.
    lock.unlock();
    return wake(use);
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
  return hold();
}

void IdleServer::sleep(Responder& out,Use& use) {
  bool was=false;
  {
    std::lock_guard lock(mutex_);
    was=asleep_;
    asleep_=true;  // refuses what arrives while the replies in progress finish
    if (use.holds) --holders_;
    use.holds=false;
    changed_.notify_all();
  }
  const auto done=turn([&] {return out.alive();},[] {return false;},[] {return Status{};},true);
  if (done) {
    out.send(200,"application/json",R"({"status":"asleep"})");
    return;
  }
  std::cerr<<"sleep failed: "<<done.error().message<<'\n';
  {
    std::lock_guard lock(mutex_);
    asleep_=was;
    changed_.notify_all();
  }
  ServeApi::reject(out,503,"the model could not be released; see the server log");
}

void IdleServer::rouse(Responder& out,Use& use) {
  bool was=false;
  {
    std::lock_guard lock(mutex_);
    was=asleep_;
    asleep_=false;
    changed_.notify_all();
  }
  use.activity=true;
  if (wake(use)) {
    out.send(200,"application/json",R"({"status":"awake"})");
    return;
  }
  {
    std::lock_guard lock(mutex_);
    asleep_=was;
    changed_.notify_all();
  }
  ServeApi::reject(out,503,"model unavailable","model_unavailable");
}

void IdleServer::handle(const HttpCall& call,Responder& out) {
  if (side_ && side_(call,out)) return;
  std::unique_lock lock(mutex_);
  if (stopping_) {
    lock.unlock();
    return ServeApi::reject(out,503,"the server is shutting down");
  }
  ++users_;
  Use use{*this};
  // Skipping the reasoning steers a running reply, which a sleep or a picture may be waiting for.
  const bool steers=call.path=="/v1/chat/completions/control";
  auto* control=live_ && (steers || (!exclusive_ && !asleep_)) ? live_.get() : &metadata_;
  if (control!=&metadata_) {
    ++holders_;
    use.holds=true;
  }
  changed_.notify_all();
  lock.unlock();
  AudioUpload upload;
  if (control->handle_control(call,out,upload) || !out.alive()) return;
  if (call.path=="/sleep") return sleep(out,use);
  if (call.path=="/wake") return rouse(out,use);
  use.activity=true;
  auto* api=wake(use);
  if (!api) {
    lock.lock();
    const bool asleep=asleep_;
    lock.unlock();
    if (asleep) return ServeApi::reject(out,503,"the model is asleep; POST /wake to load it","model_asleep");
    return ServeApi::reject(out,503,"model unavailable","model_unavailable");
  }
  if (out.alive()) api->handle_model(call,out,upload);
}
}

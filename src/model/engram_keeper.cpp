#include "model/engram_keeper.hpp"

#include <condition_variable>
#include <mutex>
#include <pthread.h>
#include <string>

namespace zero {
struct EngramKeeper::State {
  std::function<void()> wake;
  EngramKeeperTimes times;
  std::mutex mutex;
  std::condition_variable changed;
  pthread_t thread{};
  bool live=false, stop=false, fresh=false;
  std::chrono::steady_clock::time_point last{};
  static void* run(void* data) {
    auto& s=*static_cast<State*>(data);
    std::unique_lock lock(s.mutex);
    const auto news=[&] { return s.stop || s.fresh; };
    for (;;) {
      s.changed.wait(lock,news);
      while (!s.stop) {
        s.fresh=false;
        if (s.changed.wait_for(lock,s.times.interval,news)) continue;  // a lookup: the interval starts again
        if (std::chrono::steady_clock::now()-s.last>s.times.window) break;
        lock.unlock();
        s.wake();
        lock.lock();
      }
      if (s.stop) return nullptr;
    }
  }
  ~State() {
    if (!live) return;
    { std::lock_guard lock(mutex); stop=true; }
    changed.notify_all();
    (void)pthread_join(thread,nullptr);
  }
};

EngramKeeper::EngramKeeper()=default;
EngramKeeper::~EngramKeeper()=default;

Result<std::unique_ptr<EngramKeeper>> EngramKeeper::create(std::function<void()> wake, EngramKeeperTimes times) {
  auto keeper=std::unique_ptr<EngramKeeper>(new EngramKeeper);
  keeper->state_=std::make_unique<State>();
  keeper->state_->wake=std::move(wake);
  keeper->state_->times=times;
  const int error=pthread_create(&keeper->state_->thread,nullptr,State::run,keeper->state_.get());
  if (error) return failure("cannot start the engram keeper: "+std::to_string(error),ErrorCode::io);
  keeper->state_->live=true;
  return keeper;
}

void EngramKeeper::used() {
  {
    std::lock_guard lock(state_->mutex);
    state_->last=std::chrono::steady_clock::now();
    state_->fresh=true;
  }
  state_->changed.notify_all();
}
}

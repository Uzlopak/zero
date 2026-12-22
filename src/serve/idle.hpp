#pragma once
#include "serve/api.hpp"

#include <chrono>
#include <condition_variable>
#include <thread>

namespace zero::serve {
// Owns the model while in use. Requests admitted to the API include those still waiting for a slot.
class IdleServer {
 public:
  using Reload=std::function<Result<std::unique_ptr<ServeApi>>()>;
  IdleServer(std::unique_ptr<ServeApi> initial,Reload reload,std::chrono::seconds timeout);
  ~IdleServer();
  IdleServer(const IdleServer&)=delete;
  IdleServer& operator=(const IdleServer&)=delete;
  void handle(const HttpCall&,Responder&);
  Overview overview();
  // Empty while the model is released: looking does not wake it.
  CacheListing cache_listing();
  [[nodiscard]] Status cache_remove(const CachedConversation&);
  std::string cache_preview(const CachedConversation&);
  size_t sequence_count() const { return metadata_.idle_slots_; }
  void cancel();
  [[nodiscard]] Status save_cache();

 private:
  friend struct IdleServerTest;
  using Clock=std::chrono::steady_clock;
  struct Wake { bool complete=false,failed=false; };
  struct Use {
    IdleServer& owner;
    bool activity=false;
    ~Use();
  };
  void monitor();
  // Runs `work` on the loaded model, without counting as activity. False when it is released.
  bool with_live(const std::function<void(ServeApi&)>& work);
  [[nodiscard]] ServeApi* wake();
  ServeApi metadata_;
  std::unique_ptr<ServeApi> live_;
  Reload reload_;
  const std::chrono::seconds timeout_;
  Clock::time_point deadline_;
  std::mutex mutex_;
  std::condition_variable changed_;
  size_t users_=0,waiting_=0;
  bool stopping_=false,releasing_=false;
  std::shared_ptr<Wake> wake_;
  std::thread worker_;
};
}

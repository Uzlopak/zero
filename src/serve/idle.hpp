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
  // A timeout of 0 never releases the model by itself.
  IdleServer(std::unique_ptr<ServeApi> initial,Reload reload,std::chrono::seconds timeout);
  ~IdleServer();
  IdleServer(const IdleServer&)=delete;
  IdleServer& operator=(const IdleServer&)=delete;
  void handle(const HttpCall&,Responder&);
  // Routes answered before the model's own; true when it took the call. Set before the server starts.
  using Side=std::function<bool(const HttpCall&,Responder&)>;
  void attach(Side side) { side_=std::move(side); }
  // Whether this call has a valid key, or none is needed.
  bool authorized(const HttpCall& call) const { return metadata_.authorized(call); }
  // Runs `work` while no reply is running: requests in progress finish first, later ones wait for it. The model is
  // released before it unless `fits` says there is room; the next request that needs it loads it again.
  // `wanted` is asked while waiting; false gives up.
  [[nodiscard]] Status exclusive(const std::function<bool()>& wanted,const std::function<bool()>& fits,
                                 const std::function<Status()>& work);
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
    bool holds=false;  // uses the loaded model, which must not go away
    ~Use();
  };
  void monitor();
  // Runs `work` on the loaded model, without counting as activity. False when it is released.
  bool with_live(const std::function<void(ServeApi&)>& work);
  // The loaded model, held by this use.
  [[nodiscard]] ServeApi* wake(Use&);
  // POST /sleep and /wake: the operator takes the model off the GPU and gives it back.
  void sleep(Responder&,Use&);
  void rouse(Responder&,Use&);
  [[nodiscard]] Status turn(const std::function<bool()>& wanted,const std::function<bool()>& fits,
                            const std::function<Status()>& work,bool sleeping);
  ServeApi metadata_;
  std::unique_ptr<ServeApi> live_;
  Reload reload_;
  const std::chrono::seconds timeout_;
  Clock::time_point deadline_;
  std::mutex mutex_;
  std::condition_variable changed_;
  size_t users_=0,waiting_=0,holders_=0;
  bool stopping_=false,releasing_=false,exclusive_=false;
  bool asleep_=false;  // by POST /sleep: only POST /wake loads the model again
  Side side_;
  std::shared_ptr<Wake> wake_;
  std::thread worker_;
};
}

#pragma once
// "Answer now": the running replies whose thinking a second request may end.
#include <atomic>
#include <map>
#include <mutex>
#include <string>
#include <string_view>

namespace zero::serve {
class AnswerNow {
 public:
  // One reply's place in the list, held by the reply itself; it leaves when this goes away.
  class Running {
   public:
    Running()=default;
    ~Running();
    Running(const Running&)=delete;
    Running& operator=(const Running&)=delete;
    // Lists the reply under its completion id. The flag turns true once its answer is asked for.
    const std::atomic<bool>* arm(AnswerNow&,std::string id);
   private:
    AnswerNow* owner_=nullptr;
    std::string id_;
    std::atomic<bool> asked_=false;
  };
  // False when no running reply has this id.
  [[nodiscard]] bool ask(std::string_view id);
 private:
  std::mutex mutex_;
  std::map<std::string,std::atomic<bool>*,std::less<>> running_;
};
}

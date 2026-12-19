#pragma once
#include <chrono>
#include <condition_variable>
#include <cstdint>
#include <mutex>
#include <span>
#include <vector>

namespace zero::serve {
// Owned by the producing lease and its waiters. Admission serializes the
// request for a split with issuing the next feed, never with executing it.
struct PrefillFlight {
  static constexpr size_t minimum=256, maximum=65536;
  PrefillFlight(std::mutex& admission,std::condition_variable& wake,std::span<const uint32_t> input)
      :mutex(admission),ready(wake),tokens(input.begin(),input.end()) {}
  std::mutex& mutex;
  std::condition_variable& ready;
  const std::vector<uint32_t> tokens;
  size_t issued=0,target=0;
  bool done=false;

  // Return the boundary to publish if this feed reaches it.
  size_t plan(size_t end) {
    std::lock_guard lock(mutex);
    if (done) return 0;
    issued=target && target<=end?target:end;
    return issued==target?target:0;
  }
  void finish() {
    std::lock_guard lock(mutex);
    if (!done) {
      done=true;
      ready.notify_all();
    }
  }
};
}

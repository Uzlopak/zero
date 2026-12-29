// The keeper wakes only after a lookup, only while lookups keep coming, and never between lookups closer than its interval.
#include "core/test_support.hpp"
#include "model/engram_keeper.hpp"

#include <atomic>
#include <chrono>
#include <thread>

using namespace zero;
using namespace std::chrono_literals;

int main() {
  std::atomic<int> wakes{0};
  const auto wake=[&] { ++wakes; };
  {
    const auto keeper=test_value(EngramKeeper::create(wake,{.interval=2ms,.window=60ms}));
    std::this_thread::sleep_for(20ms);
    test_require(!wakes,"woke before any lookup");
    keeper->used();
    std::this_thread::sleep_for(200ms);
    const int first=wakes;
    test_require(first>=3,"no wake-ups after a lookup");
    test_require(first<=31,"woke more often than once an interval");
    std::this_thread::sleep_for(50ms);
    test_require(wakes==first,"kept waking after the window");
    keeper->used();
    std::this_thread::sleep_for(100ms);
    test_require(wakes>first,"a later lookup did not start it again");
  }
  wakes=0;
  {
    const auto keeper=test_value(EngramKeeper::create(wake,{.interval=200ms,.window=1000ms}));
    for (int i=0;i<20;++i) {
      keeper->used();
      std::this_thread::sleep_for(5ms);
    }
    test_require(!wakes,"woke although lookups came closer together than the interval");
  }
  const auto start=std::chrono::steady_clock::now();
  {
    const auto keeper=test_value(EngramKeeper::create(wake,{.interval=10s,.window=20s}));
    keeper->used();
    std::this_thread::sleep_for(5ms);
  }
  test_require(std::chrono::steady_clock::now()-start<2s,"destruction waited out the interval");
}

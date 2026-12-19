#pragma once
#include "serve/generate.hpp"
#include <algorithm>
#include <chrono>

namespace zero::agent {
struct PrefillSpan {
  using Clock=std::chrono::steady_clock;
  size_t tokens;
  Clock::time_point begin,end;
};

// Replay only. This runs inside ScheduledModel's turn, excluding the wait
// to acquire it. Each slot writes its own timeline until the workers join.
template<class Base>
class PrefillProbe final:public Base {
 public:
  PrefillProbe(Base&& base,size_t chunk,std::vector<PrefillSpan>* events)
      :Base(std::move(base)),chunk_(chunk),events_(events) {}
  size_t prefill_chunk() const override { return std::min(chunk_,Base::prefill_chunk()); }
  [[nodiscard]] Status feed(std::span<const uint32_t> tokens,size_t following) override {
    if (!events_ || !following) return Base::feed(tokens,following);
    const auto start=PrefillSpan::Clock::now();
    ZERO_CHECK(Base::feed(tokens,following));
    events_->push_back({tokens.size(),start,PrefillSpan::Clock::now()});
    return {};
  }
 private:
  size_t chunk_;
  std::vector<PrefillSpan>* events_;
};
}

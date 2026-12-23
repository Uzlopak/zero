#pragma once
#include "serve/generate.hpp"
#include <algorithm>
#include <chrono>

namespace zero::agent {
struct PrefillSpan {
  using Clock=std::chrono::steady_clock;
  size_t tokens;
  Clock::time_point begin,end;
  Clock::time_point pause{},resume{};
};

// Replay only. This runs inside ScheduledModel's turn, excluding the wait
// to acquire it. Each slot writes its own timeline until the workers join.
template<class Base>
class PrefillProbe final:public Base {
 public:
  PrefillProbe(Base&& base,size_t chunk,std::vector<PrefillSpan>* events,bool slices_only=false)
      :Base(std::move(base)),chunk_(chunk),events_(events),slices_only_(slices_only) {}
  size_t prefill_chunk() const override { return std::min(chunk_,Base::prefill_chunk()); }
  size_t prefill_piece(size_t count) const override { return Base::prefill_piece(std::min(count,chunk_)); }
  [[nodiscard]] Result<bool> feed_layers(std::span<const uint32_t> tokens,size_t following,
                                         const std::function<void()>& yield) override {
    if (slices_only_) return false;
    if (!events_) return Base::feed_layers(tokens,following,yield);
    PrefillSpan span{tokens.size(),PrefillSpan::Clock::now(),{}};
    ZERO_ASSIGN(done,Base::feed_layers(tokens,following,[&] {
      span.pause=PrefillSpan::Clock::now();
      yield();
      span.resume=PrefillSpan::Clock::now();
    }));
    span.end=PrefillSpan::Clock::now();
    if (done) events_->push_back(span);
    return done;
  }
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
  bool slices_only_;
};
}

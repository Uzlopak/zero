#pragma once
#include "runner/cache_trace.hpp"
#include "serve/generate.hpp"

namespace zero::serve {
struct SessionTrace: CacheTrace {
  TokenSink observe;
  std::vector<uint32_t> input;
  size_t previous=0;
  size_t park_attempts=0;
  double park_ms=0;
  bool visual=false;
  Generation result;
  static inline thread_local SessionTrace* active=nullptr;
  struct Scope {
    SessionTrace* previous=active;
    CacheTrace* prior=CacheTrace::current;
    explicit Scope(SessionTrace* trace) {active=trace;CacheTrace::current=trace;}
    ~Scope() {active=previous;CacheTrace::current=prior;}
  };
};
}

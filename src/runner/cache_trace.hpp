#pragma once
#include "runner/growth_trace.hpp"
#include <chrono>
#include <cstddef>
#include <cstdint>
#include <optional>
#include <string_view>

namespace zero {
// A request stays on its HTTP worker through admission and checkpoint work.
// Joint decode can execute on another worker, so device totals are wave-wide.
struct CacheTrace {
  using Clock=std::chrono::steady_clock;
  Clock::time_point ready{},acquired{},restored{};
  size_t slot=SIZE_MAX,matched=0,copied=0;
  size_t prefill_offer=0,waited_for=0;
  size_t matching_kv=0,fork_at=0,prefill_feeds=0,prefill_yields=0,recurrent_bytes=0;
  std::optional<size_t> predicted_cached;
  std::optional<GrowthTrace> growth;
  bool growth_error=false;
  std::optional<double> predicted_ms;
  size_t disk_staging_bytes=0,message_start=0,conversation_start=0;
  double disk_wait_ms=0;
  double lookup_ms=0,apply_ms=0,capture_ms=0;
  std::string_view source="none",miss="";
  static inline thread_local CacheTrace* current=nullptr;
  static double elapsed(Clock::time_point start) {
    return std::chrono::duration<double,std::milli>(Clock::now()-start).count();
  }
};
}

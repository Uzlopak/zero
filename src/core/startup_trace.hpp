#pragma once
#include "core/status.hpp"
#include <chrono>
#include <cstdint>
#include <limits>
#include <string>
#include <string_view>
#include <vector>

namespace zero {
struct StartupMetrics {
  uint64_t mapped_bytes=0, source_bytes=0, prepared_bytes=0;
  uint64_t buffer_bytes=0, allocated_bytes=0, allocations=0;
  uint64_t files=0, cache_hits=0, pipelines=0;
  uint64_t read_bytes=0,preparation_dispatches=0,preparation_submissions=0;
};
struct StartupEntry {
  static constexpr size_t no_parent=std::numeric_limits<size_t>::max();
  std::string name;
  size_t parent=no_parent;
  uint64_t calls=0, minor_faults=0, major_faults=0;
  double inclusive_ms=0, self_ms=0, max_ms=0;
  StartupMetrics metrics{};
};
struct StartupMetadata {
  std::string model, revision, working_tree, device;
  uint64_t file_bytes=0, tensors=0, vocabulary=0;
  uint32_t context=0, prefill_batch=0;
  bool expert_prefill=false;
};
class StartupScope;
// One opt-in recorder per calling thread. Disabled scopes do not sample time
// or resource usage, so ordinary inference keeps its existing behavior.
class StartupTrace {
 public:
  StartupTrace();
  ~StartupTrace();
  StartupTrace(const StartupTrace&)=delete;
  StartupTrace& operator=(const StartupTrace&)=delete;
  const std::vector<StartupEntry>& entries() const { return entries_; }
  [[nodiscard]] Result<std::string> mermaid(const StartupMetadata&) const;
 private:
  friend class StartupScope;
  using Clock=std::chrono::steady_clock;
  struct Frame { size_t entry; Clock::time_point start; double children_ms=0; uint64_t minor=0,major=0; };
  size_t enter(std::string_view);
  void leave(size_t);
  void add(size_t,StartupMetrics);
  static thread_local StartupTrace* current_;
  StartupTrace* previous_;
  std::vector<StartupEntry> entries_;
  std::vector<Frame> stack_;
  bool invalid_=false;
};
class StartupScope {
 public:
  explicit StartupScope(std::string_view name);
  ~StartupScope() { finish(); }
  StartupScope(const StartupScope&)=delete;
  StartupScope& operator=(const StartupScope&)=delete;
  void finish();
  void add(StartupMetrics metrics);
 private:
  StartupTrace* trace_=nullptr;
  size_t entry_=0;
};
}

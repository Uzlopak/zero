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
  uint64_t mapped_bytes=0, uploaded_bytes=0, kernels=0;
};
struct StartupEntry {
  static constexpr size_t no_parent=std::numeric_limits<size_t>::max();
  std::string name;
  size_t parent=no_parent;
  uint64_t calls=0, minor_faults=0, major_faults=0;
  double inclusive_ms=0, self_ms=0, max_ms=0;
  StartupMetrics metrics{};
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
  // The phases as an indented tree: time, self time, calls, page faults and bytes. Fails while a phase runs or
  // after unbalanced or overflowing use.
  [[nodiscard]] Result<std::string> table() const;
  [[nodiscard]] Result<std::string> mermaid() const;  // the same tree as a flowchart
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

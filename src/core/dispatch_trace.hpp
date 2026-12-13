#pragma once
// --trace-graph: the dispatches of one traced phase, batch by batch in recorded order, as a Mermaid flowchart.
#include "core/status.hpp"

#include <cstdint>
#include <span>
#include <string>
#include <string_view>
#include <vector>

namespace zero {
struct DispatchInfo {
  std::string_view name, section;  // the kernel's dispatch name and the part of the model that recorded it
  bool waits=true;                 // a barrier follows: the next dispatch waits for this one and those beside it
};

// While one is alive on a thread, every profiled submission adds its dispatch times to it.
class DispatchTrace {
 public:
  DispatchTrace() : previous_(current_) { current_=this; }
  ~DispatchTrace() { current_=previous_; }
  DispatchTrace(const DispatchTrace&)=delete;
  DispatchTrace& operator=(const DispatchTrace&)=delete;
  static DispatchTrace* current() { return current_; }
  // One submission of the batch `batch`: a time (0: it did not run) and the weight bytes read per dispatch.
  void add(const void* batch, std::span<const DispatchInfo>, std::span<const double> ms, std::span<const uint64_t> weight_bytes);
  // Times and bytes are means per run; the edges are execution order and barriers, not data flow.
  std::string mermaid(std::string_view phase, size_t tokens, double seconds) const;

 private:
  struct Node {
    std::string name, section;
    bool waits=true;
    double ms=0;
    uint64_t weight_bytes=0, runs=0;
  };
  struct Batch {
    const void* key;
    uint64_t submissions=0;
    std::vector<Node> nodes;
  };
  static inline thread_local DispatchTrace* current_=nullptr;
  DispatchTrace* previous_;
  std::vector<Batch> batches_;
};

// A label's text inside a Mermaid ["..."].
std::string mermaid_text(std::string_view text);
// Writes `directory`/`name`.mmd.
[[nodiscard]] Status write_graph(const std::string& directory, std::string_view name, std::string_view text);
}

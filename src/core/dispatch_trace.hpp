#pragma once
// --trace-graph: the dispatches of one traced phase, batch by batch in recorded order, as a Mermaid flowchart.
#include "core/status.hpp"

#include <array>
#include <cstdint>
#include <map>
#include <span>
#include <string>
#include <string_view>
#include <vector>

namespace zero {
// How a dispatch was launched, and what its kernel takes of the hardware. 0 (occupancy: below 0): unknown.
struct DispatchLaunch {
  std::array<uint32_t,3> grid{}, block{};  // workgroups, and lanes a group; a block of 0: not a kernel launch
  uint32_t slm_bytes=0, registers=0, subgroup=0;  // shared memory a group, GRFs a thread, logical subgroup
  double occupancy=-1;  // occupancy_percent()
  bool indirect=false;  // a kernel writes the grid, so the recorded one is not what ran
  uint32_t spill_bytes=0;  // scratch the kernel spills registers to, a thread
  bool beside=false;     // counters are on, but it runs beside others, which they cannot tell apart
};
// Hardware counters around one dispatch; ns 0: none.
struct DispatchCounters {
  double ns=0;                                              // the counted time
  double active=0, stall=0, occupancy=0, fpu=0, xmx=0, send=0;  // percent
  double ipc=0, mhz=0;
  double read_bytes=0, write_bytes=0;                       // memory traffic
};
// The device's Xe cores, and what each holds.
struct DeviceThreads {
  uint32_t cores=0, threads_per_core=0;  // threads at 128 registers; 256 halve them
  uint32_t slm_bytes=0;                  // shared local memory; the driver reports only a group's limit, taken here
};
// Theoretical, not measured: the percentage of the device's hardware threads this launch's groups can hold at
// once, limited by threads (fewer with 256 registers) and by shared memory per core. Below 0: unknown.
double occupancy_percent(const DispatchLaunch&, const DeviceThreads&);

struct DispatchInfo {
  std::string_view name, section;  // the kernel's dispatch name and the part of the model that recorded it
  bool waits=true;                 // a barrier follows: the next dispatch waits for this one and those beside it
  DispatchLaunch launch{};
};

// While one is alive on a thread, every profiled submission adds its dispatch times to it.
class DispatchTrace {
 public:
  DispatchTrace() : previous_(current_) { current_=this; }
  ~DispatchTrace() { current_=previous_; }
  DispatchTrace(const DispatchTrace&)=delete;
  DispatchTrace& operator=(const DispatchTrace&)=delete;
  static DispatchTrace* current() { return current_; }
  std::string_view context() const {return context_;}
  // Bind serialized GPU workers to one recorder. The caller owns serialization
  // and keeps the recorder alive until every bound worker has returned.
  class Scope {
   public:
    Scope(DispatchTrace& trace,std::string context)
      :trace_(trace),previous_(current_),context_(std::move(trace.context_)) {
      current_=&trace;trace.context_=std::move(context);
    }
    ~Scope() {trace_.context_=std::move(context_);current_=previous_;}
    Scope(const Scope&)=delete;
    Scope& operator=(const Scope&)=delete;
   private:
    DispatchTrace& trace_;
    DispatchTrace* previous_;
    std::string context_;
  };
  // One submission of the batch `batch`: a time (0: it did not run), the weight bytes read and, where known, the
  // start and hardware counters per dispatch.
  void add(const void* batch, std::span<const DispatchInfo>, std::span<const double> ms, std::span<const uint64_t> weight_bytes,
           std::span<const double> start_ms={},
           std::span<const DispatchCounters> counters={});
  // A line for the summary node, e.g. why there are no counters.
  void note(std::string text) { note_=std::move(text); }
  void annotate(std::string text) {
    if (!note_.empty()) text+=" | "+note_;
    note_=std::move(text);
  }
  struct Cost { double ms=0; uint64_t weight_bytes=0; };
  std::map<std::string,Cost> costs() const;
  // Times and bytes are means per run; the edges are execution order and barriers, not data flow.
  std::string mermaid(std::string_view phase, size_t count, double seconds, std::string_view units="tokens") const;
  double kernel_ms() const;

 private:
  struct Node {
    std::string name, section;
    bool waits=true;
    DispatchLaunch launch;
    double ms=0, gap_ms=0, min_ms=0, max_ms=0;
    uint64_t weight_bytes=0, runs=0, gaps=0, counted=0;
    DispatchCounters counters;  // sums; all but the bytes weighted by ns
  };
  struct Batch {
    const void* key;
    std::string context;
    uint64_t submissions=0;
    std::vector<Node> nodes;
  };
  static inline thread_local DispatchTrace* current_=nullptr;
  DispatchTrace* previous_;
  std::vector<Batch> batches_;
  std::string note_;
  std::string context_;
};

// A label's text inside a Mermaid ["..."].
std::string mermaid_text(std::string_view text);
// Writes `directory`/`name`.mmd.
[[nodiscard]] Status write_graph(const std::string& directory, std::string_view name, std::string_view text);
}

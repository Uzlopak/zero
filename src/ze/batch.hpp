#pragma once
#include "core/dispatch_trace.hpp"
#include "ze/buffer.hpp"
#include "ze/module.hpp"
#include <cstdint>
#include <array>
#include <bit>
#include <functional>
#include <initializer_list>
#include <map>
#include <memory>
#include <optional>
#include <span>
#include <string>
#include <utility>
#include <vector>

namespace zero {
// What a profile sums per dispatch name: GPU time and weight bytes read.
struct ZeCost {
  double ms=0;
  uint64_t weight_bytes=0;
};
using ZeProfile=std::map<std::string,ZeCost>;

// One kernel argument: a buffer's address or a 32-bit word. The value is captured when
// the dispatch is added; buffers must outlive the batch.
class ZeArg {
 public:
  ZeArg(const ZeBuffer& buffer) : buffer_(&buffer) {}
  // The address `byte_offset` bytes into the buffer (e.g. past an id list header).
  ZeArg(const ZeBuffer& buffer, size_t byte_offset) : buffer_(&buffer), offset_(byte_offset) {}
  [[nodiscard]] static ZeArg u32(uint32_t value) { return ZeArg(value); }
  [[nodiscard]] static ZeArg f32(float value) { return ZeArg(std::bit_cast<uint32_t>(value)); }
  // A contiguous extent from the argument's offset, e.g. the routed experts; checked by add().
  [[nodiscard]] ZeArg reads(uint64_t bytes) const { ZeArg part=*this; part.read_=bytes; part.extent_=true; return part; }
  // Total traffic including repeated reads of the same buffer; may exceed its allocation.
  [[nodiscard]] ZeArg traffic(uint64_t bytes) const { ZeArg part=*this; part.read_=bytes; part.extent_=false; return part; }
  [[nodiscard]] Status validate() const {
    if (!buffer_) return read_ ? Status{failure("a scalar argument has no buffer to read")} : Status{};
    if (offset_>=buffer_->size()) return failure("a buffer argument is empty or starts past its end");
    if (extent_ && *read_>buffer_->size()-offset_) return failure("a read extent exceeds its buffer");
    return {};
  }
  // What the dispatch reads of the weights: 0 unless the buffer is tagged as weights.
  uint64_t weight_bytes() const {
    if (!buffer_ || !buffer_->weights() || offset_>=buffer_->size()) return 0;
    return read_.value_or(buffer_->size()-offset_);
  }
  const ZeBuffer* buffer() const { return buffer_; }
  uint32_t word() const { return word_; }
  size_t offset() const { return offset_; }
 private:
  explicit ZeArg(uint32_t word) : word_(word) {}
  const ZeBuffer* buffer_{};
  size_t offset_{};
  uint32_t word_{};
  std::optional<uint64_t> read_;
  bool extent_=false;
};

// Indirect launch arguments over a run of dispatches, so the host (or a kernel) can skip
// them: each gated dispatch takes the next slot, whose grid is kept in `grids` and copied
// to or cleared in `args`. A zero grid launches no work.
// A gate that a kernel sets (`on_gpu`) keeps `args` in device memory, and the batch flushes it
// before the first dispatch behind the gate: the command streamer reads launch arguments
// through the GPU's cache, and in shared memory it kept a stale line past a kernel's write.
// The host never opens or closes such a gate, and a kernel must write its arguments in
// every run that reaches its dispatches.
struct ZeGate {
  // kSlots: the default, and what a GPU gate (mtp_gate) writes.
  static constexpr uint32_t kSlots = 64, kStrideBytes = 16;
  [[nodiscard]] static Result<ZeGate> create(ZeContext&, bool on_gpu = false, uint32_t slots = kSlots);
  ZeBuffer args, grids;
  uint32_t used = 0, slots = kSlots;
  bool on_gpu = false;
  // A dispatch whose group count along `axis` follows the rows of a run: ceil(rows * times / per), of the rows from `at` on, at most `rows`.
  // It runs only with `from` <= rows of the run < `below`, so that two kernels can share a job by length.
  struct Spread { uint32_t axis=0, per=1, times=1, at=0, rows=UINT32_MAX, from=0, below=UINT32_MAX; };
  struct Follower { uint32_t slot; Spread spread; std::array<uint32_t,3> grid; };
  std::vector<Follower> followers;
  // Between submissions: sets the grids for a run of `rows` rows. open() then applies them.
  void resize(uint32_t rows) const;
  [[nodiscard]] Status open() const;   // between submissions: the gated dispatches run; GPU gates are rejected
  [[nodiscard]] Status close() const;  // ... or are skipped
};
static_assert(sizeof(ze_group_count_t)<=ZeGate::kStrideBytes);

// A resource borrowed by a conditional graph, including across deferred continuations.
struct ZeBatchResource {
  [[nodiscard]] virtual Status acquire()=0;
  virtual void release()=0;
 protected:
  ~ZeBatchResource()=default;
};

// Records dependent dispatches once into a command list (and a timed copy for profiled runs) and runs it as
// often as needed.
// A dispatch waits for the one before it unless that one was added with wait = false (independent work).
class ZeBatch {
 public:
  [[nodiscard]] static Result<ZeBatch> create(ZeContext&, uint32_t capacity, bool conditional = false);
  ~ZeBatch();
  ZeBatch(ZeBatch&&) noexcept;
  ZeBatch& operator=(ZeBatch&&) noexcept;
  ZeBatch(const ZeBatch&) = delete;
  ZeBatch& operator=(const ZeBatch&) = delete;

  [[nodiscard]] Status add(std::string name, const ZeKernel&, std::array<uint32_t,3> grid,
                           std::array<uint32_t,3> group, std::initializer_list<ZeArg>, bool wait = true);
  // A conditional list jumps over a host handshake when the GPU-written device word is 1.
  // On 0, finish() invokes service before the next dispatch. Failure skips the rest of the list.
  // When needs_idle requests it, drain the queue before service and resume at
  // the following list. This permits mapping device pages between submissions.
  // `during` records dispatches between the request and its wait: they run on a hit too, and on a miss while
  // the host serves. A drained service starts after them.
  [[nodiscard]] Status on_miss(const ZeBuffer& hit, std::function<Status()> service,
                               std::function<bool()> needs_idle={}, std::function<Status()> during={});
  // The dispatches `record` adds are jumped over when the word is 1. Neither block holds another.
  [[nodiscard]] Status if_missed(const ZeBuffer& hit, std::function<Status()> record);
  [[nodiscard]] Status use(ZeBatchResource&);
  // Keep captured storage alive through every replay and the final queue drain.
  [[nodiscard]] Status retain(const ZeContext&,std::shared_ptr<const void> storage);
  // Dispatches added while a gate is set launch indirectly through it; nullptr ends.
  // Record a GPU producer outside the gate, then set_gate() after every write to rearm its flush.
  void set_gate(ZeGate* gate) { gate_ = gate; flush_gate_ = gate && gate->on_gpu; }
  // Dispatches outside any gate launch through this one instead, so that their group counts can follow a run's rows.
  void set_base(ZeGate* gate) { base_ = gate; }
  // The next dispatch follows the rows. Ignored without a base gate.
  void spread(ZeGate::Spread next) { if (base_) spread_ = next; }
  bool follows_rows() const { return base_!=nullptr; }
  // The part of the model the following dispatches belong to, for --trace-graph.
  void set_section(std::string section) { section_ = std::move(section); }
  [[nodiscard]] Status prepare();
  // Dispatches added after hold() wait, at run time, until the host calls release(): the GPU works through
  // the ones before while the host prepares inputs for the rest. At most one hold per batch.
  [[nodiscard]] Status hold();
  // Returns when the GPU is done. With profiling the per-dispatch timestamps are kept.
  [[nodiscard]] Status run(bool profile = false);
  // Submit prepared lists in order on the first batch's queue and wait once, without profiling.
  // All must share a context, end in a barrier, and have no hold, conditional service or pending execution.
  [[nodiscard]] static Status run_all(std::span<ZeBatch> batches);
  // run() in steps: start() submits, release() lets a held batch go past its hold, finish() waits for the GPU.
  // After start(), release() and finish() must follow, even when the host's own work failed.
  [[nodiscard]] Status start(bool profile = false);
  [[nodiscard]] Status release();
  [[nodiscard]] Status finish();
  struct Times {
    std::vector<double> dispatch_ms, dispatch_start_ms;
    std::vector<uint64_t> dispatch_weight_bytes;  // 0 if a host gate skipped it
    double total_ms = 0.0;
  };
  [[nodiscard]] Result<Times> timings() const;
  // Hardware counters of the last profiled run, per dispatch; all zero without ZET_ENABLE_METRICS.
  [[nodiscard]] Result<std::vector<DispatchCounters>> counters() const;
  // Times from each dispatch's {start, end} ticks of a `bits`-wide counter that wraps; weight bytes are not set.
  [[nodiscard]] static Times times_from(const std::vector<std::pair<uint64_t,uint64_t>>& spans, uint32_t bits,
                                        double tick_ns);
  size_t size() const { return names_.size(); }
  const std::string& name(size_t i) const { return names_[i]; }

 private:
  struct State;
  ZeBatch() = default;
  [[nodiscard]] Status usable() const;  // not moved from, and no add() failed half way
  [[nodiscard]] Status predicated(const ZeBuffer& hit) const;
  // A dispatch that was jumped over in the last profiled run.
  [[nodiscard]] bool skipped(size_t i) const;
  std::unique_ptr<State> state_;
  std::vector<std::string> names_;
  std::string section_;
  std::vector<std::string> sections_;
  std::vector<bool> waits_;
  std::vector<bool> skippable_;  // per dispatch: recorded inside if_missed()
  bool skipping_=false;
  std::vector<uint64_t> weight_bytes_;
  std::vector<DispatchLaunch> shapes_;  // for --trace-graph
  std::vector<const uint32_t*> launch_;  // a host gate's launch arguments for the dispatch, else null
  ZeGate *gate_ = nullptr, *base_ = nullptr;
  std::optional<ZeGate::Spread> spread_;
  bool flush_gate_ = false;
  bool prepared_ = false, profiled_ = false, started_ = false, profiling_ = false;
  bool broken_ = false;
};
}

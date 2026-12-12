#pragma once
#include "ze/ze_buffer.hpp"
#include "ze/ze_module.hpp"
#include <array>
#include <bit>
#include <initializer_list>
#include <memory>
#include <string>
#include <vector>

namespace zero {
// One kernel argument: a buffer's address or a 32-bit word. The value is captured when
// the dispatch is added; buffers must outlive the batch.
class ZeArg {
 public:
  ZeArg(const ZeBuffer& buffer) : buffer_(&buffer) {}
  // The address `byte_offset` bytes into the buffer (e.g. past an id list header).
  ZeArg(const ZeBuffer& buffer, size_t byte_offset) : buffer_(&buffer), offset_(byte_offset) {}
  [[nodiscard]] static ZeArg u32(uint32_t value) { return ZeArg(value); }
  [[nodiscard]] static ZeArg f32(float value) { return ZeArg(std::bit_cast<uint32_t>(value)); }
  const ZeBuffer* buffer() const { return buffer_; }
  uint32_t word() const { return word_; }
  size_t offset() const { return offset_; }
 private:
  explicit ZeArg(uint32_t word) : word_(word) {}
  const ZeBuffer* buffer_{};
  size_t offset_{};
  uint32_t word_{};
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
  void open() const;   // between submissions: the gated dispatches run
  void close() const;  // ... or are skipped
};

// Records dependent dispatches once into a command list (and a timed copy for profiled runs) and runs it as
// often as needed.
// A dispatch waits for the one before it unless that one was added with wait = false (independent work).
class ZeBatch {
 public:
  [[nodiscard]] static Result<ZeBatch> create(ZeContext&, uint32_t capacity);
  ~ZeBatch();
  ZeBatch(ZeBatch&&) noexcept;
  ZeBatch& operator=(ZeBatch&&) noexcept;
  ZeBatch(const ZeBatch&) = delete;
  ZeBatch& operator=(const ZeBatch&) = delete;

  [[nodiscard]] Status add(std::string name, const ZeKernel&, std::array<uint32_t,3> grid,
                           std::array<uint32_t,3> group, std::initializer_list<ZeArg>, bool wait = true);
  // Dispatches added while a gate is set launch indirectly through it; nullptr ends.
  void set_gate(ZeGate* gate) { gate_ = gate; flush_gate_ = gate && gate->on_gpu; }
  [[nodiscard]] Status prepare();
  // Dispatches added after hold() wait, at run time, until the host calls release(): the GPU works through
  // the ones before while the host prepares inputs for the rest. At most one hold per batch.
  [[nodiscard]] Status hold();
  // Returns when the GPU is done. With profiling the per-dispatch timestamps are kept.
  [[nodiscard]] Status run(bool profile = false);
  // run() in steps: start() submits, release() lets a held batch go past its hold, finish() waits for the GPU.
  // After start(), release() and finish() must follow, even when the host's own work failed.
  [[nodiscard]] Status start(bool profile = false);
  [[nodiscard]] Status release();
  [[nodiscard]] Status finish();
  struct Times {
    std::vector<double> dispatch_ms, dispatch_start_ms;
    double total_ms = 0.0;
  };
  [[nodiscard]] Result<Times> timings() const;
  size_t size() const { return names_.size(); }
  const std::string& name(size_t i) const { return names_[i]; }

 private:
  struct State;
  ZeBatch() = default;
  std::unique_ptr<State> state_;
  std::vector<std::string> names_;
  ZeGate* gate_ = nullptr;
  bool flush_gate_ = false;
  bool prepared_ = false, profiled_ = false, started_ = false, profiling_ = false;
};
}

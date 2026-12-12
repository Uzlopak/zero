#pragma once
// The DFlash 2 drafter's context on the GPU: for each tapped trunk layer t, the attention-half hyper-connection read
// of layer t + 1 (the mixed rows its attention takes as input), kept per position in a ring of `rows` positions.
// Position p's taps are one row of slots * width floats, slot k the k-th target layer. The copies are recorded into
// the decode, verify and prefill batches and read the run's position from its step buffer, so a recorded batch
// follows the sequence.
#include "qwen4/ze/qwen4_ze_kernel.hpp"
#include "qwen4/ze/qwen4_ze_weights.hpp"
#include "ze/ze_batch.hpp"

#include <vector>

namespace zero {
class Qwen4ZeTaps {
 public:
  [[nodiscard]] static Result<Qwen4ZeTaps> create(ZeContext&, const std::string& directory, Qwen4ZeWeights&,
                                                  std::vector<uint32_t> targets, uint32_t layers, uint32_t rows,
                                                  uint32_t width);
  uint32_t slots() const { return uint32_t(targets_.size()); }
  uint32_t rows() const { return rows_; }
  uint32_t width() const { return width_; }
  const ZeBuffer& ring() const { return *ring_; }
  // When `layer` reads after a tapped layer: copies the `m` rows of `mixed` to positions step[0] ..
  // step[0] + m - 1. `step` is the run's buffer, its first word the first position.
  [[nodiscard]] Status record(ZeBatch&, uint32_t layer, const ZeBuffer& mixed, const ZeBuffer& step, uint32_t m) const;
  // Position `position`'s taps, slots * width floats.
  [[nodiscard]] Status read(ZeContext&, uint32_t position, std::vector<float>& out) const;

 private:
  Qwen4ZeTaps(Qwen4ZeKernel kernel, std::vector<uint32_t> targets, const ZeBuffer* ring, uint32_t rows, uint32_t width)
      : kernel_(std::move(kernel)), targets_(std::move(targets)), ring_(ring), rows_(rows), width_(width) {}
  Qwen4ZeKernel kernel_;
  std::vector<uint32_t> targets_;
  const ZeBuffer* ring_;
  uint32_t rows_, width_;
};
}

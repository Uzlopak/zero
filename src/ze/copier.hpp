#pragma once
// Pipelined copies into device memory: two host staging slots, so the caller fills one while the GPU
// copies the other.
#include "ze/buffer.hpp"

#include <cstdint>
#include <memory>
#include <span>

namespace zero {
class ZeCopier {
 public:
  ZeCopier() noexcept;
  ~ZeCopier();  // waits for the copies still running
  ZeCopier(ZeCopier&&) noexcept;
  ZeCopier& operator=(ZeCopier&&) noexcept;
  // `bytes` is the size of each slot.
  [[nodiscard]] static Result<ZeCopier> create(ZeContext&, size_t bytes);
  size_t capacity() const noexcept;
  // The next slot's host memory, once the GPU has read what it last held.
  [[nodiscard]] Result<std::span<uint8_t>> acquire();
  // Starts copying the first `bytes` of the acquired slot to `destination`.
  [[nodiscard]] Status submit(void* destination, size_t bytes);
  // Returns once every submitted copy has ended.
  [[nodiscard]] Status wait();

 private:
  struct State;
  std::unique_ptr<State> state_;
};
}

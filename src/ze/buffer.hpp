#pragma once
#include "ze/context.hpp"
#include <cstddef>
#include <utility>

namespace zero {
// Zero-filled, 64-byte aligned USM. On this integrated GPU both kinds are system memory, but they carry
// different caching attributes.
// shared: one allocation both the CPU and the GPU address. device: GPU-only memory with full GPU caching:
// mapped() is its device address, not for the host to touch; fill and copy it through ZeContext.
// host: host memory the GPU copies to and from directly, not zero-filled; for what is only copied.
// device_unfilled: as device, but not zero-filled; for buffers the caller writes whole.
enum class ZeMemory { shared, device, host, device_unfilled };

class ZeBuffer {
 public:
  ZeBuffer() = default;
  [[nodiscard]] static Result<ZeBuffer> create(ZeContext&, size_t bytes, ZeMemory memory = ZeMemory::shared);
  // `bytes` of `owner` from `offset`, owning nothing: valid while the owner lives (see ZeArena).
  [[nodiscard]] static Result<ZeBuffer> view(const ZeBuffer& owner, size_t offset, size_t bytes);
  ~ZeBuffer();
  ZeBuffer(const ZeBuffer&) = delete;
  ZeBuffer& operator=(const ZeBuffer&) = delete;
  ZeBuffer(ZeBuffer&& other) noexcept { swap(other); }
  ZeBuffer& operator=(ZeBuffer&& other) noexcept {
    ZeBuffer(std::move(other)).swap(*this);
    return *this;
  }
  void* mapped() const noexcept { return pointer_; }
  size_t size() const noexcept { return size_; }
  // Model weights: ZeBatch adds their sizes per dispatch, for the bandwidth ledger (qwen4_ze_check --profile).
  void mark_weights() { weights_=true; }
  bool weights() const noexcept { return weights_; }
  template<class T> T* data() const noexcept { return static_cast<T*>(pointer_); }

 private:
  void swap(ZeBuffer& other) noexcept {
    std::swap(context_,other.context_);
    std::swap(pointer_,other.pointer_);
    std::swap(size_,other.size_);
    std::swap(weights_,other.weights_);
  }
  ze_context_handle_t context_{};  // null for a view
  void* pointer_{};
  size_t size_{};
  bool weights_=false;
};
}

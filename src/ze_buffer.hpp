#pragma once
#include "ze_context.hpp"
#include <cstddef>
#include <utility>

namespace zero {
// Shared USM: one allocation both the CPU and the GPU address, zero-filled,
// 64-byte aligned. On this integrated GPU it is ordinary system memory.
class ZeBuffer {
 public:
  ZeBuffer() = default;
  [[nodiscard]] static Result<ZeBuffer> create(ZeContext&, size_t bytes);
  ~ZeBuffer();
  ZeBuffer(const ZeBuffer&) = delete;
  ZeBuffer& operator=(const ZeBuffer&) = delete;
  ZeBuffer(ZeBuffer&& other) noexcept { swap(other); }
  ZeBuffer& operator=(ZeBuffer&& other) noexcept {
    ZeBuffer(std::move(other)).swap(*this);
    return *this;
  }
  void* mapped() const { return pointer_; }
  size_t size() const { return size_; }
  template<class T> T* data() const { return static_cast<T*>(pointer_); }

 private:
  void swap(ZeBuffer& other) noexcept {
    std::swap(context_,other.context_);
    std::swap(pointer_,other.pointer_);
    std::swap(size_,other.size_);
  }
  ze_context_handle_t context_{};
  void* pointer_{};
  size_t size_{};
};
}

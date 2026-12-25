#pragma once
#include "ze/context.hpp"
#include <cstddef>
#include <utility>

namespace zero {
// Zero-filled USM, 64-byte aligned by default. On this integrated GPU both kinds are system memory, but they carry
// different caching attributes.
// shared: one allocation both the CPU and the GPU address. device: GPU-only memory with full GPU caching:
// mapped() is its device address, not for the host to touch; fill and copy it through ZeContext.
// host: host memory the GPU reads and copies directly, not zero-filled; for what is only copied, and for weights the
// host tiles in place.
// device_unfilled: as device, but not zero-filled; for buffers the caller writes whole.
enum class ZeMemory { shared, device, host, device_unfilled };

class ZeBuffer {
 public:
  // Borrows its ZeContext: destroy buffers before that context, after all commands using their storage finish.
  // Moving an owner transfers its allocation; replacing or destroying it invalidates every view of that allocation.
  ZeBuffer() = default;
  // Alignment must be a nonzero power of two and is requested from the driver explicitly.
  [[nodiscard]] static Result<ZeBuffer> create(ZeContext&, size_t bytes, ZeMemory memory = ZeMemory::shared,
                                               size_t alignment = 64);
  // Non-owning byte range: valid while the backing allocation lives, including after its owner moves (see ZeArena).
  // Arbitrary byte offsets are allowed; a view does not inherit the allocation's alignment.
  [[nodiscard]] static Result<ZeBuffer> view(const ZeBuffer& owner, size_t offset, size_t bytes);
  ~ZeBuffer();
  ZeBuffer(const ZeBuffer&) = delete;
  ZeBuffer& operator=(const ZeBuffer&) = delete;
  ZeBuffer(ZeBuffer&& other) noexcept { swap(other); }
  ZeBuffer& operator=(ZeBuffer&& other) noexcept {
    ZeBuffer(std::move(other)).swap(*this);
    return *this;
  }
  // Constness applies to this handle, not the storage: like span<T>, a const handle permits writes.
  void* mapped() const noexcept { return pointer_; }
  size_t size() const noexcept { return size_; }
  // Origin of the backing allocation; views retain it but do not own the allocation.
  ze_context_handle_t allocation_context() const noexcept { return context_; }
  // Per-handle weight tag for ZeBatch's bandwidth ledger. New views copy it; existing views are unchanged.
  // Tag before creating views, or mark each view directly (as weight views from ZeArena are marked).
  void mark_weights() { weights_=true; }
  bool weights() const noexcept { return weights_; }
  // Unchecked address cast: dereferencing needs alignment for T, enough bytes and host-accessible storage.
  // In particular, access an unaligned byte view as bytes; copy device memory through ZeContext.
  template<class T> T* data() const noexcept { return static_cast<T*>(pointer_); }

 private:
  friend class ZePagedMemory;
  friend class ZeBoundaryMemory;
  void swap(ZeBuffer& other) noexcept {
    std::swap(context_,other.context_);
    std::swap(pointer_,other.pointer_);
    std::swap(size_,other.size_);
    std::swap(weights_,other.weights_);
    std::swap(owns_,other.owns_);
  }
  ze_context_handle_t context_{};  // allocation origin, including views
  void* pointer_{};
  size_t size_{};
  bool weights_=false, owns_=false;
};
}

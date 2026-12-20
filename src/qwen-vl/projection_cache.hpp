#pragma once
#include "model/vision.hpp"
#include "ze/buffer.hpp"
#include "ze/batch.hpp"
#include <initializer_list>
#include <memory>
#include <span>
#include <vector>
namespace zero::vl {
using ProjectionKey=std::shared_ptr<const ImageBytes>;
struct ProjectionEntry;
struct ProjectionCacheState;
class ProjectionCharge;
class ProjectionMemory {
 public:
  size_t live_bytes() const;
  size_t peak_bytes() const;
 private:
  friend struct ProjectionEntry;
  friend class ProjectionCache;
  friend class ProjectionCharge;
  struct State;
  explicit ProjectionMemory(size_t limit);
  [[nodiscard]] bool reserve(size_t bytes);
  void release(size_t bytes);
  std::unique_ptr<State> state_;
};
class ProjectionLease {
 public:
  ProjectionLease()=default;
  explicit operator bool() const noexcept { return bool(entry_); }
  VisionGrid grid() const;
  ProjectionKey key() const;
  std::span<const float> host_rows() const;
  const ZeBuffer* device_rows() const;
  std::shared_ptr<const ZeBuffer> share_device_rows() const {
    return {entry_,device_rows()};
  }
  size_t bytes() const;
  // Keep the entry alive through command-list replay and destruction.
  [[nodiscard]] Status retain(ZeContext&,ZeBatch&) const;
 private:
  friend class ProjectionCache;
  friend class ProjectionDeviceWrite;
  friend class ProjectionHostWrite;
  explicit ProjectionLease(std::shared_ptr<const ProjectionEntry> entry):entry_(std::move(entry)) {}
  std::shared_ptr<const ProjectionEntry> entry_;
};
// Host output is allocated only after its full live-budget reservation.
class ProjectionHostWrite {
 public:
  ProjectionHostWrite()=default;
  ProjectionHostWrite(ProjectionHostWrite&&) noexcept=default;
  ProjectionHostWrite& operator=(ProjectionHostWrite&&) noexcept=default;
  ProjectionHostWrite(const ProjectionHostWrite&)=delete;
  ProjectionHostWrite& operator=(const ProjectionHostWrite&)=delete;
  std::span<float> rows() const noexcept;
  [[nodiscard]] Result<ProjectionLease> seal() &&;
  // Only for an exact copy of a completed GPU output whose finite flag is 1.
  [[nodiscard]] Result<ProjectionLease> seal_after_gpu(uint32_t finite_flag) &&;
 private:
  friend class ProjectionCache;
  explicit ProjectionHostWrite(std::shared_ptr<ProjectionEntry> entry):entry_(std::move(entry)) {}
  std::shared_ptr<ProjectionEntry> entry_;
};
// Producer-only handle. Seal only after its GPU finite flag has been read as 1.
class ProjectionDeviceWrite {
 public:
  ProjectionDeviceWrite()=default;
  ProjectionDeviceWrite(ProjectionDeviceWrite&&) noexcept=default;
  ProjectionDeviceWrite& operator=(ProjectionDeviceWrite&&) noexcept=default;
  ProjectionDeviceWrite(const ProjectionDeviceWrite&)=delete;
  ProjectionDeviceWrite& operator=(const ProjectionDeviceWrite&)=delete;
  const ZeBuffer* buffer() const noexcept;
  // Pin pending GPU writes before submission, including cancellation paths.
  [[nodiscard]] Status retain(ZeContext&,ZeBatch&) const;
  [[nodiscard]] Result<ProjectionLease> seal(uint32_t finite_flag) &&;
 private:
  friend class ProjectionCache;
  explicit ProjectionDeviceWrite(std::shared_ptr<ProjectionEntry> entry):entry_(std::move(entry)) {}
  std::shared_ptr<ProjectionEntry> entry_;
};
struct ProjectionCacheStats { size_t resident_entries=0,resident_bytes=0; };
// One fixed projector/context. ZeContext must outlive the cache and every device lease.
// Cache methods are synchronized; producer writes finish before publication or consumer use.
class ProjectionCache {
 public:
  [[nodiscard]] static Result<ProjectionCache> create(ZeContext* context,size_t resident_limit=64u<<20,
                                                       size_t live_limit=128u<<20,size_t max_entries=16);
  [[nodiscard]] Result<ProjectionLease> make_host(ProjectionKey,VisionGrid,std::vector<float> rows);
  [[nodiscard]] Result<ProjectionHostWrite> make_host_write(ProjectionKey,VisionGrid);
  [[nodiscard]] Result<ProjectionDeviceWrite> make_device(ProjectionKey,VisionGrid);
  [[nodiscard]] ProjectionLease lookup(std::span<const uint8_t> key) const;
  // Publish only after all batch misses have succeeded; entries may be too large to cache.
  [[nodiscard]] Status publish(std::span<const ProjectionLease> entries);
  [[nodiscard]] Status publish(std::initializer_list<ProjectionLease> entries) { return publish(std::span(entries.begin(),entries.size())); }
  void clear();
  ProjectionCacheStats stats() const;
  std::shared_ptr<const ProjectionMemory> memory() const { return memory_; }
 private:
  ProjectionCache(ZeContext* ctx,std::shared_ptr<ProjectionCacheState> state,std::shared_ptr<ProjectionMemory> memory)
    :context_(ctx),state_(std::move(state)),memory_(std::move(memory)) {}
  ZeContext* context_{};
  std::shared_ptr<ProjectionCacheState> state_;
  std::shared_ptr<ProjectionMemory> memory_;
};
}

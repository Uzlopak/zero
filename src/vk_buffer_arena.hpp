#pragma once
#include "vk_buffer.hpp"
#include <vector>
#include <span>

namespace zero {
// Separate VkBuffer handles preserve descriptor lengths and dependency identities.
// Only their memory bindings share a bump-allocated, persistently mapped block.
class BufferArena {
 public:
  explicit BufferArena(VkDeviceContext& ctx, VkDeviceSize chunk=64ull<<20, VkDeviceSize small=16ull<<20)
      :ctx_(ctx),chunk_(chunk),small_(small) {}
  ~BufferArena();
  [[nodiscard]] static Result<std::unique_ptr<BufferArena>> device_local(VkDeviceContext&,VkDeviceSize slab=2ull<<30,
      std::span<const VkDeviceSize> sizes={});
  BufferArena(const BufferArena&)=delete;
  BufferArena& operator=(const BufferArena&)=delete;
  class Scope {
   public:
    explicit Scope(BufferArena& arena):slot_(arena.mapped_?&current_:&device_current_),previous_(*slot_) { *slot_=&arena; }
    ~Scope() { *slot_=previous_; }
    Scope(const Scope&)=delete;
    Scope& operator=(const Scope&)=delete;
   private: BufferArena** slot_; BufferArena* previous_;
  };
 private:
  friend class Buffer;
  [[nodiscard]] Status bind(Buffer&, const VkMemoryRequirements&);
  [[nodiscard]] Result<std::shared_ptr<ArenaMemory>> allocate_block(VkDeviceSize,uint32_t);
  [[nodiscard]] Status prefetch();
  [[nodiscard]] Status plan_device(std::span<const VkDeviceSize>);
  static thread_local BufferArena* current_;
  static thread_local BufferArena* device_current_;
  VkDeviceContext& ctx_;
  VkDeviceSize chunk_,small_;
  VkDeviceSize allocation_limit_=UINT64_MAX;
  bool mapped_=true;
  struct SlabPlan { VkDeviceSize bytes; uint32_t type; };
  std::vector<SlabPlan> plan_;
  bool planned_=false;
  std::vector<std::shared_ptr<ArenaMemory>> blocks_;
  struct Reserve;
  std::shared_ptr<Reserve> reserve_;
};
}

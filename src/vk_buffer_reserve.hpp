#pragma once
#include "vk_buffer_arena.hpp"
#include <pthread.h>

namespace zero {
// One joinable allocation ahead; only the main thread binds memory or changes
// arena placement. The arena and Vulkan context outlive this worker's join.
struct BufferArena::Reserve {
  [[nodiscard]] static Result<std::shared_ptr<Reserve>> create(BufferArena&,SlabPlan);
  ~Reserve();
  [[nodiscard]] Result<std::shared_ptr<ArenaMemory>> wait();
  BufferArena* arena=nullptr;
  SlabPlan plan{};
 private:
  static void* run(void*);
  pthread_t thread{};
  bool started=false;
  Result<std::shared_ptr<ArenaMemory>> result=failure("weight slab allocation has not completed",ErrorCode::internal);
};
}

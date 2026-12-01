#include "vk_buffer_reserve.hpp"
#include "startup_trace.hpp"
#include <iostream>

namespace zero {
Result<std::shared_ptr<BufferArena::Reserve>> BufferArena::Reserve::create(BufferArena& arena,SlabPlan plan) {
  auto reserve=std::make_shared<Reserve>();
  reserve->arena=&arena; reserve->plan=plan;
  const auto error=pthread_create(&reserve->thread,nullptr,run,reserve.get());
  if (error) return failure("weight slab worker creation failed: "+std::to_string(error),ErrorCode::internal);
  reserve->started=true;
  return reserve;
}
void* BufferArena::Reserve::run(void* argument) {
  auto& reserve=*static_cast<Reserve*>(argument);
  reserve.result=reserve.arena->allocate_block(reserve.plan.bytes,reserve.plan.type);
  return nullptr;
}
Result<std::shared_ptr<ArenaMemory>> BufferArena::Reserve::wait() {
  if (started) {
    const auto error=pthread_join(thread,nullptr);
    if (error) return failure("weight slab worker join failed: "+std::to_string(error),ErrorCode::internal);
    started=false;
  }
  return std::move(result);
}
BufferArena::Reserve::~Reserve() {
  if (started) pthread_join(thread,nullptr);
}
Status BufferArena::prefetch() {
  if (planned_ && !reserve_ && blocks_.size()<plan_.size()) {
    ZERO_ASSIGN(reserve,Reserve::create(*this,plan_[blocks_.size()]));
    reserve_=std::move(reserve);
  }
  return {};
}
BufferArena::~BufferArena() {
  if (!reserve_) return;
  StartupScope cleanup("Release unused prefetched weight slab");
  const auto reserved=reserve_->wait();
  if (!reserved) std::cerr<<"weight slab cleanup: "<<reserved.error().message<<'\n';
  else cleanup.add({.allocated_bytes=reserve_->plan.bytes,.allocations=1});
}
}

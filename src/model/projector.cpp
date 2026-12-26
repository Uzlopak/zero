// What every projector shares: a prepared prompt becomes a lease of its rows.
#include "model/projector.hpp"

namespace zero {
Result<VisionCacheLease> Projector::prepare_lease(std::span<const int32_t> tokens,std::vector<ImageBytes>&& images) {
  ZERO_ASSIGN(plan,prepare(tokens,images,true));
  auto entry=VisionCacheEntry::create(scope_,std::move(plan),std::move(images));
  if (!entry) return failure(entry.error().message,ErrorCode::internal);
  return std::move(*entry).release();
}
}

#pragma once
#include "model/vision.hpp"
#include <atomic>
#include <memory>

namespace zero {

// Construct one immutable scope for each loaded projector, preprocessing and
// decoder configuration. Replace the scope when any compatibility input changes.
struct VisionCacheScope {
  const VisionTokens markers;
  const uint32_t ple_image_id, hidden_size, context;
  mutable std::atomic<size_t> retained{0};
};

struct VisionCacheLease {
  std::shared_ptr<const VisionPrompt> prompt;
  // Retained vector storage. Charge once per shared prompt, including after eviction.
  size_t retained_bytes;
};

class VisionCacheEntry {
 public:
  // Validates the complete prompt before moving its backing allocations.
  [[nodiscard]] static Result<VisionCacheEntry> create(
      std::shared_ptr<const VisionCacheScope> scope, VisionPrompt&& prompt, std::vector<ImageBytes>&& images);

  [[nodiscard]] static Result<VisionCacheEntry> create_shared(
      std::shared_ptr<const VisionCacheScope> scope, VisionPrompt&& prompt, VisionKeys images);

  [[nodiscard]] VisionCacheLease release() && { return std::move(lease_); }

  // The key may be prepared without embedded rows. A null key is a text request.
  // Keep the returned ownership while queued and pass it to submitted work until completion.
  [[nodiscard]] std::optional<VisionCacheLease> acquire(
      const VisionCacheScope* scope, const VisionPrompt* key) const;

 private:
  VisionCacheEntry(std::shared_ptr<const VisionCacheScope> scope, VisionCacheLease lease)
      : scope_(std::move(scope)), lease_(std::move(lease)) {}

  std::shared_ptr<const VisionCacheScope> scope_;
  VisionCacheLease lease_;
};

}

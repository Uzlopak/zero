#pragma once
#include "core/status.hpp"
#include <memory>
#include <span>
#include <vector>

namespace zero {
struct VisionTokens { int32_t start,pad,end; };
struct VisionGrid { uint32_t width,height; };
// Matches uint4 in the vision kernels. A zero row keeps the text embedding.
struct VisionPosition {
  uint32_t time,height,width,row;
  bool operator==(const VisionPosition&) const = default;
};
using ImageBytes=std::vector<uint8_t>;
struct VisionSpan {
  size_t start;
  uint32_t width,height;
  bool operator==(const VisionSpan&) const = default;
};
// The enclosing server fixes the projector and preprocessing settings. Compare
// compressed input bytes exactly, including their order, even for equal grids.
struct VisionCacheScope;
struct VisionIdentity {
  std::vector<VisionSpan> spans;
  std::shared_ptr<const std::vector<ImageBytes>> images;
  std::shared_ptr<const VisionCacheScope> scope;
  bool operator==(const VisionIdentity& other) const {
    return scope==other.scope && spans==other.spans &&
        (images==other.images || (images && other.images && *images==*other.images));
  }
};
struct VisionPrompt {
  VisionIdentity identity;
  std::vector<int32_t> tokens;
  std::vector<VisionPosition> positions;
  std::vector<float> embeddings;
};
[[nodiscard]] Result<VisionPrompt> vision_prompt(std::span<const int32_t>,VisionTokens,
                                                 std::span<const VisionGrid>,uint32_t context);
}

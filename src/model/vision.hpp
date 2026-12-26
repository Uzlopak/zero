#pragma once
#include "core/status.hpp"
#include <cstddef>
#include <cstdint>
#include <memory>
#include <span>
#include <vector>

namespace zero {
// Floats in one device image row, which is the decoder width image input on the device needs.
inline constexpr uint32_t vision_device_width=2048;
struct VisionTokens { int32_t start,pad,end; };
struct VisionGrid { uint32_t width,height; };
// Matches uint4 in the vision kernels. A zero row keeps the text embedding.
struct VisionPosition {
  uint32_t time,height,width,row;
  bool operator==(const VisionPosition&) const = default;
};
using ImageBytes=std::vector<uint8_t>;
using VisionKeys=std::vector<std::shared_ptr<const ImageBytes>>;
[[nodiscard]] VisionKeys vision_keys(std::vector<ImageBytes>&& images);
class ZeContext;
class ZeBuffer;
struct VisionDeviceRows {
  // The context outlives every pin, even if an HTTP request outlives the cache.
  std::shared_ptr<ZeContext> context;
  std::vector<std::shared_ptr<const ZeBuffer>> buffers;
};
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
  std::shared_ptr<const VisionKeys> images;
  std::shared_ptr<const VisionCacheScope> scope;
  bool operator==(const VisionIdentity& other) const {
    if (scope!=other.scope || spans!=other.spans) return false;
    if (images==other.images) return true;
    if (!images || !other.images || images->size()!=other.images->size()) return false;
    for (size_t i=0;i<images->size();++i) {
      const auto& a=(*images)[i];
      const auto& b=(*other.images)[i];
      if (a!=b && (!a || !b || *a!=*b)) return false;
    }
    return true;
  }
};
struct VisionPrompt {
  VisionIdentity identity;
  std::vector<int32_t> tokens;
  std::vector<VisionPosition> positions;
  std::vector<float> embeddings;
  std::shared_ptr<const VisionDeviceRows> device;
};
[[nodiscard]] Result<VisionPrompt> vision_prompt(std::span<const int32_t>,VisionTokens,
                                                 std::span<const VisionGrid>,uint32_t context);
}

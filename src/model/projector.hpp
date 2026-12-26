#pragma once
#include "model/vision_cache_identity.hpp"
#include <cstddef>
#include <cstdint>
#include <memory>
#include <span>
#include <string>
#include <vector>

namespace zero {
class Tokenizer;
class GgufFile;
struct Qwen4Config;
inline constexpr size_t max_image_bytes=16u<<20, max_images=8;
class Projector {
 public:
  virtual ~Projector()=default;
  [[nodiscard]] static Result<std::shared_ptr<Projector>> open(const std::string& path,
      const GgufFile&,const Qwen4Config&,const Tokenizer&,uint32_t context,const std::string& directory={});
  [[nodiscard]] static Result<std::shared_ptr<Projector>> open_device(const std::string& path,
      const GgufFile&,const Qwen4Config&,const Tokenizer&,uint32_t context,
      std::shared_ptr<ZeContext>,const std::string& kernel_directory);
  struct Counters { size_t decodes=0,projections=0,tower_runs=0; };
  virtual Counters counters() const { return {}; }
  [[nodiscard]] virtual Result<VisionPrompt> prepare(std::span<const int32_t> tokens,
      std::span<const ImageBytes> images,bool encode)=0;
  [[nodiscard]] virtual Result<VisionCacheLease> prepare_lease(std::span<const int32_t>,std::vector<ImageBytes>&&);
  size_t retained_bytes() const { return scope_->retained.load(std::memory_order_relaxed); }
 protected:
  Projector(VisionTokens markers,uint32_t ple,uint32_t hidden,uint32_t context)
      :scope_(std::make_shared<const VisionCacheScope>(markers,ple,hidden,context)) {}
  const std::shared_ptr<const VisionCacheScope> scope_;
};
}

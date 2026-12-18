#pragma once
#include "model/vision.hpp"
#include <memory>

namespace zero {
class Tokenizer;
class GgufFile;
struct Qwen4Config;
inline constexpr size_t max_image_bytes=16u<<20, max_images=8;
class Projector {
 public:
  virtual ~Projector()=default;
  [[nodiscard]] static Result<std::shared_ptr<Projector>> open(const std::string& path,const std::string& model,
      const GgufFile&,const Qwen4Config&,const Tokenizer&,uint32_t context);
  [[nodiscard]] virtual Result<VisionPrompt> prepare(std::span<const int32_t> tokens,
      std::span<const ImageBytes> images,bool encode)=0;
};
}

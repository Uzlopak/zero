#pragma once
// Reference pictures for editing: fitted to the models' 32-pixel cells, and as rows of the text encoder.
#include "core/status.hpp"
#include "model/vision.hpp"
#include "qwen-image/text_image.hpp"
#include <memory>
#include <span>
#include <string>
#include <vector>

namespace zero { class ZeContext; class GgufFile; }

namespace zero::qwen_image {
struct SeenPicture {
  VisionGrid grid;            // cells of 32x32 pixels
  std::vector<uint8_t> rgba;  // the fitted picture, opaque, for the VAE
  TextImage image;            // its rows for the text encoder; `start` is left to the caller
};
class VisionGpu {
 public:
  // `projector` is a Qwen3-VL mmproj with DeepStack. It is not read after creation; the context must outlive the object.
  [[nodiscard]] static Result<std::unique_ptr<VisionGpu>> create(ZeContext&, const std::string& kernel_directory,
                                                                 const GgufFile& projector);
  ~VisionGpu();
  // Decodes a picture file, fits it to at most `cells` cells and encodes it.
  [[nodiscard]] Result<SeenPicture> encode(std::span<const uint8_t> file, uint32_t cells);
  uint32_t output_width() const;
  std::span<const uint32_t> deep_blocks() const;
 private:
  struct State;
  VisionGpu();
  std::unique_ptr<State> state_;
};
}

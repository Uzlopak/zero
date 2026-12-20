#pragma once
#include "model/vision.hpp"
#include "ze/buffer.hpp"

namespace zero {
// The public position map keeps global row numbers. Only the decoder's private
// embedding lookup can reuse physical rows for repeated images.
struct VisionUpload {
  std::vector<const ZeBuffer*> unique;
  std::vector<VisionPosition> remapped;
  size_t bytes=0;
};
[[nodiscard]] Status check_vision_device_buffer(ZeContext&,const ZeBuffer&);
[[nodiscard]] Result<VisionUpload> plan_vision_upload(ZeContext&,const VisionPrompt&,size_t row_count);
}

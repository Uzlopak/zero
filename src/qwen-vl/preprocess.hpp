#pragma once
#include "qwen-vl/grid.hpp"
#include "qwen-vl/placement.hpp"
#include "qwen-vl/resize.hpp"
#include "qwen-vl/resize_record.hpp"

namespace zero::vl {
struct PreparedImage {
  VisionGrid grid;
  ZeBuffer pixels;  // Borrowed until the next prepare. RGB8 or merge-ordered F16 patches.
  ResizePlacement placement;
  bool packed;
};

// Serialized per context. The caller keeps the kernel and context alive and
// finishes consuming each image before preparing the next one.
class ImagePreprocessor final : private PixelStorage {
 public:
  ImagePreprocessor(ZeContext& ctx, const ZeKernel& kernel, const ZeKernel* resize_patch = nullptr)
      : ctx_(ctx), kernel_(kernel), resize_patch_(resize_patch) {}
  ImagePreprocessor(const ImagePreprocessor&) = delete;
  ImagePreprocessor& operator=(const ImagePreprocessor&) = delete;
  [[nodiscard]] Result<PreparedImage> prepare(std::span<const uint8_t> bytes, uint32_t context,
                                               ImageLabels labels = {});
  [[nodiscard]] size_t retained_bytes() const;
  [[nodiscard]] Result<PreparedImage> prepare_rgb(std::span<const uint8_t>, uint32_t width,
                                                  uint32_t height, uint32_t context);
 private:
  [[nodiscard]] Result<PreparedImage> finish(PixelView, uint32_t context);
  [[nodiscard]] Status grow(DecodeBuffer&, size_t) override;
  [[nodiscard]] Status ensure(ZeBuffer&, size_t, ZeMemory);
  ZeContext& ctx_;
  const ZeKernel& kernel_;
  const ZeKernel* resize_patch_;
  ZeBuffer input_, upload_, output_;
  DecodeWorkspace decode_;
  ResizeWorkspace cpu_;
  std::optional<ResizeShape> previous_;
  ResizeRecording recording_;
};
}

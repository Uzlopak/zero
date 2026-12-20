#pragma once
#include "qwen-vl/placement.hpp"
#include "ze/batch.hpp"

namespace zero::vl {
// One live recording. Its external input, output, context and kernel must
// remain alive and stable until reset(), re-recording or destruction.
class ResizeRecording {
 public:
  [[nodiscard]] Status record(ZeContext&, const ZeKernel&, ResizeShape,
                              const ZeBuffer& input, const ZeBuffer& output,
                              const ZeKernel* resize_patch = nullptr);
  [[nodiscard]] Status run();
  void reset() { batch_.reset(); shape_.reset(); }
  std::optional<ResizeShape> shape() const { return shape_; }
  size_t retained_bytes() const { return temp_.size() + horizontal_.size() + vertical_.size(); }
 private:
  ZeBuffer temp_, horizontal_, vertical_;
  std::optional<ResizeShape> shape_;
  std::optional<ZeBatch> batch_;
};
}

#pragma once
#include "core/status.hpp"
#include "model/vision.hpp"
#include "qwen-vl/image_format.hpp"
#include <memory>
#include <span>
#include <string>
namespace zero {
class ZeContext;
class ZeBuffer;
namespace vl {
class ProjectorWeights;
struct PipelineImage {
  std::span<const uint8_t> bytes;
  VisionGrid grid;
  const ZeBuffer* output;
  ImageLabels labels{};
};
// Context and weights outlive the pipeline. Calls are serialized and complete
// before returning; output is caller-owned device FP32 [grid.height*grid.width,2048].
class Pipeline {
 public:
  [[nodiscard]] static Result<Pipeline> create(ZeContext&,const ProjectorWeights&,const std::string& kernel_directory);
  ~Pipeline();
  Pipeline(Pipeline&&) noexcept;
  Pipeline& operator=(Pipeline&&) noexcept;
  Pipeline(const Pipeline&)=delete;
  Pipeline& operator=(const Pipeline&)=delete;
  [[nodiscard]] Status encode(std::span<const uint8_t> bytes,uint32_t context,VisionGrid expected,
                               const ZeBuffer& output,ImageLabels labels={});
  [[nodiscard]] Status encode_group(std::span<const PipelineImage>,uint32_t context);
  size_t retained_bytes() const;
  // High-water mark of retained buffers sampled at stage boundaries; excludes
  // transient allocations, command lists, weights and caller-owned output.
  size_t peak_retained_bytes() const;
 private:
  struct Impl;
  explicit Pipeline(std::unique_ptr<Impl>);
  std::unique_ptr<Impl> impl_;
};
}
}

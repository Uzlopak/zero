#pragma once

#include "vk_buffer.hpp"
#include "vk_pipeline.hpp"

#include <array>
#include <memory>
#include <span>

namespace zero {

inline constexpr uint32_t kXmxMaxGrid = 24;
inline constexpr uint32_t kXmxInt8RegisterLimit = 96;

struct Nvfp4GpuInputs {
  std::span<const float> input, norm, router, gate_scale, down_scale;
  std::span<const uint8_t> gate_up, down;
  bool file_backed = false;
};

enum class Nvfp4CacheMode { cold, warm };

class Nvfp4Gpu {
 public:
  Nvfp4Gpu(PipelineSpec spec, const Nvfp4GpuInputs& tensors, bool xmx, bool timing = false,
           bool phased = false, Nvfp4CacheMode cache = Nvfp4CacheMode::cold);
  ~Nvfp4Gpu();
  Nvfp4Gpu(const Nvfp4Gpu&) = delete;
  Nvfp4Gpu& operator=(const Nvfp4Gpu&) = delete;

  double dispatch(uint32_t grid);
  PipelineDiagnostics diagnostics() const { return pipeline_->diagnostics(); }
  std::array<PipelineDiagnostics, 3> phase_diagnostics() const;
  std::array<double, 3> phase_ms() const { return phase_ms_; }
  bool uses_xmx_int8() const { return xmx_int8_; }
  std::span<const float> output() const;
  std::span<const uint32_t> routed_experts() const;
  bool gate_imported() const { return gate_import_.imported(); }
  bool down_imported() const { return down_import_.imported(); }

 private:
  void destroy_resources();
  VkDeviceContext ctx_;
  PipelineSpec spec_;
  bool xmx_, xmx_int8_;
  Nvfp4CacheMode cache_;
  std::unique_ptr<ComputePipeline> pipeline_;
  std::unique_ptr<PhasePipelines> phases_;
  Buffer input_, norm_, router_, gate_, down_, gate_scale_, down_scale_;
  HostImportedBuffer gate_import_, down_import_;
  Buffer handoff_, output_, state_, routing_, eviction_;
  VkCommandPool pool_{};
  VkCommandBuffer command_{};
  VkDescriptorPool descriptors_{};
  VkDescriptorSet set_{};
  VkQueryPool queries_{};
  std::array<double, 3> phase_ms_{};
};

void require_xmx_diagnostics(const PipelineDiagnostics&, bool int8);
uint32_t xmx_grid_limit(uint32_t compiled_slm_bytes);
enum class Nvfp4RoutingFixture { spread, shared };
int run_real_nvfp4(const std::string& path, uint32_t layer, bool xmx, bool timing,
                   uint32_t requested_grid = 0, bool phased = false, uint32_t batch = 4,
                   Nvfp4RoutingFixture fixture = Nvfp4RoutingFixture::spread,
                   Nvfp4CacheMode cache = Nvfp4CacheMode::cold);

} // namespace zero

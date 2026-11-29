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
  [[nodiscard]] static Result<Nvfp4Gpu> create(
      PipelineSpec spec, const Nvfp4GpuInputs& tensors, bool xmx, bool timing = false,
      bool phased = false, Nvfp4CacheMode cache = Nvfp4CacheMode::cold);
  ~Nvfp4Gpu();
  Nvfp4Gpu(Nvfp4Gpu&&) noexcept;
  Nvfp4Gpu& operator=(Nvfp4Gpu&&) noexcept;
  Nvfp4Gpu(const Nvfp4Gpu&) = delete;
  Nvfp4Gpu& operator=(const Nvfp4Gpu&) = delete;

  [[nodiscard]] Result<double> dispatch(uint32_t grid);
  [[nodiscard]] Result<PipelineDiagnostics> diagnostics() const;
  [[nodiscard]] Result<std::array<PipelineDiagnostics, 3>> phase_diagnostics() const;
  std::array<double, 3> phase_ms() const;
  bool uses_xmx_int8() const;
  std::span<const float> output() const;
  std::span<const uint32_t> routed_experts() const;
  bool gate_imported() const;
  bool down_imported() const;

 private:
  struct Impl;
  explicit Nvfp4Gpu(std::unique_ptr<Impl>);
  std::unique_ptr<Impl> impl_;
};

[[nodiscard]] Status require_xmx_diagnostics(const PipelineDiagnostics&, bool int8);
uint32_t xmx_grid_limit(uint32_t compiled_slm_bytes);
enum class Nvfp4RoutingFixture { spread, shared };
int run_real_nvfp4(const std::string& path, uint32_t layer, bool xmx, bool timing,
                   uint32_t requested_grid = 0, bool phased = false, uint32_t batch = 4,
                   Nvfp4RoutingFixture fixture = Nvfp4RoutingFixture::spread,
                   Nvfp4CacheMode cache = Nvfp4CacheMode::cold);

} // namespace zero

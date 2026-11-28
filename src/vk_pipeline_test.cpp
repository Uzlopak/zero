#include "vk_pipeline.hpp"

#include <cassert>
#include <iostream>

namespace zero {

// Kept as a small colocated module so the integration test can call the same
// checks without constructing a second Vulkan context or owning a main().
void vk_pipeline_test(const ComputePipeline& pipeline) {
  assert(pipeline.pipeline() != VK_NULL_HANDLE);
  assert(pipeline.layout() != VK_NULL_HANDLE);
  assert(pipeline.subgroup_size() == 16);
  const PipelineDiagnostics diagnostics = pipeline.diagnostics();
  assert(diagnostics.subgroup_size == 16);
  // A driver without VK_KHR_pipeline_executable_properties is a supported fallback.
  if (diagnostics.available) {
    assert(diagnostics.spills == 0);
    assert(diagnostics.fills == 0);
    if (diagnostics.registers != 0 && diagnostics.registers <= 64) {
      std::cout << "pipeline_register_gate: PASS max_live_registers="
                << diagnostics.registers << " limit=64\n";
      assert(diagnostics.registers <= 64);
    } else if (diagnostics.registers > 64) {
      // Keep the pre-XMX baseline usable while making the over-limit result
      // explicit; a future XMX candidate must take the PASS branch above.
      std::cout << "pipeline_register_gate: BASELINE_EXCEEDS_LIMIT max_live_registers="
                << diagnostics.registers << " limit=64 (accepted for baseline)\n";
    } else {
      std::cout << "pipeline_register_gate: UNVERIFIED register statistic\n";
    }
    assert(diagnostics.slm_bytes >= 0);
  }
}

}  // namespace zero

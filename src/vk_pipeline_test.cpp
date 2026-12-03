#include "nvfp4_gpu.hpp"
#include "test_support.hpp"
#include <cstdio>
#include <fstream>
#include <iostream>

namespace zero {
void vk_pipeline_test(const ComputePipeline& pipeline, uint32_t expected_width) {
  test_require(pipeline.pipeline() && pipeline.layout() && pipeline.subgroup_size() == expected_width,
               "invalid pipeline handles or requested width");
  const auto d = test_value(pipeline.diagnostics());
  test_require(d.subgroup_size == expected_width,"pipeline executable width differs from its contract");
  if (d.available) {
    test_require(d.register_spill_stats && d.live_register_stats && d.spill_stats && d.fill_stats,
                 "pipeline register/spill/fill statistics were not recognized");
    test_require(d.instruction_count > 0 && d.send_count > 0 && d.cycle_count > 0,
                 "pipeline compiler counters were not recognized");
    test_require(d.spills == 0 && d.fills == 0,"pipeline spilled");
    if (d.registers) test_require(d.registers <= kXmxInt8RegisterLimit,"pipeline register budget exceeded");
  }
  VkDeviceContext inert;
  PipelineSpec bad{}; bad.hidden = 0;
  auto invalid = ComputePipeline::create(inert,"missing.spv",bad);
  test_require(!invalid && invalid.error().code == ErrorCode::invalid_argument,"zero pipeline dimension accepted");
  auto missing = ComputePipeline::create(inert,"build/zero-vk-pipeline-missing.spv",{});
  test_require(!missing && missing.error().code == ErrorCode::io,"missing SPIR-V did not report IO error");
  const char* path = "build/zero-vk-pipeline-invalid.spv";
  { std::ofstream out(path,std::ios::binary); out << "bad"; test_require(bool(out),"could not write invalid-module fixture"); }
  auto malformed = ComputePipeline::create(inert,path,{});
  test_require(!malformed && malformed.error().code == ErrorCode::validation,"bad SPIR-V accepted");
  test_require(std::remove(path) == 0,"invalid-module fixture cleanup failed");
  ComputePipeline empty;
  test_require(!empty.dispatch(VK_NULL_HANDLE),"empty pipeline dispatched");
  test_require(!empty.dispatch_indirect(VK_NULL_HANDLE,VK_NULL_HANDLE,1),"invalid indirect dispatch accepted");
  test_require(!empty.diagnostics(false),"empty pipeline diagnostic accepted");
  auto moved = std::move(empty);
  test_require(!empty.pipeline() && !moved.pipeline(),"empty pipeline move failed");
  PhasePipelines phases;
  test_require(!phases.record(VK_NULL_HANDLE,VK_NULL_HANDLE,VK_NULL_HANDLE),"empty phase pipelines recorded");
  test_require(!phases.diagnostics(),"empty phase diagnostics accepted");
  std::array<PipelineDiagnostics,3> unchecked{};
  auto unverified = PhasePipelines::require_diagnostics(unchecked);
  test_require(!unverified && unverified.error().code == ErrorCode::validation,"unverified phase statistics accepted");
  for (auto& value : unchecked) { value.subgroup_size=16; value.registers=32; value.register_spill_stats=true; }
  test_require(!PhasePipelines::require_diagnostics(unchecked),"legacy SIMD16 phase accepted");
  for (auto& value : unchecked) value.subgroup_size=8;
  test_ok(PhasePipelines::require_diagnostics(unchecked));
  unchecked[1].spills = 1;
  test_require(!PhasePipelines::require_diagnostics(unchecked),"phase spill accepted");
  unchecked[1].spills = 0; unchecked[0].registers = 57;
  test_require(!PhasePipelines::require_diagnostics(unchecked),"route phase register excess accepted");
}
}

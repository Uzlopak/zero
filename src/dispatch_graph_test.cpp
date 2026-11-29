#include "test_support.hpp"
#include "dispatch_graph.hpp"
#include "non_moe_gpu.hpp"
#include <algorithm>
#include <iostream>

namespace zero {
namespace {
void require(bool valid, const char* message) {
  if (!valid) test_require(false, message);
}
RecordedCommand barrier(std::string purpose = "dependency") {
  RecordedCommand c;
  c.is_barrier = true;
  c.purpose = std::move(purpose);
  c.barrier.srcStageMask = c.barrier.dstStageMask = VK_PIPELINE_STAGE_2_COMPUTE_SHADER_BIT;
  c.barrier.srcAccessMask = VK_ACCESS_2_SHADER_STORAGE_WRITE_BIT;
  c.barrier.dstAccessMask = VK_ACCESS_2_SHADER_STORAGE_READ_BIT | VK_ACCESS_2_SHADER_STORAGE_WRITE_BIT;
  return c;
}
DispatchGraph fixture() {
  DispatchGraph g;
  g.scopes.push_back({"Block 0 \"quoted\" <input>", 0, -1, 0});
  g.dispatches = {
      {"producer", "producer_shader", 0, 20, {3,2,1}, {{1,3,256,true}}},
      {"consumer", "consumer_shader", 0, 45, {2,1,1}, {{1,0,256,false},{2,3,128,true}}},
      {"overwrite", "overwrite_shader", 0, 46, {1,1,1}, {{1,3,256,true}}}};
  g.commands = {{false,0},barrier(),{false,1},barrier(),{false,2},barrier("host readback")};
  return g;
}
void test_dependencies_and_rendering() {
  auto g = fixture();
  const auto deps = test_value(g.dependencies());
  require(std::ranges::any_of(deps, [](auto d) {
    return d.producer == 0 && d.consumer == 1 && d.buffer == 1 &&
           d.barrier_command == 1 && d.hazard == BufferHazard::raw;
  }), "RAW dependency did not point to the recorded barrier");
  require(std::ranges::any_of(deps, [](auto d) {
    return d.producer == 1 && d.consumer == 2 && d.hazard == BufferHazard::war;
  }), "WAR execution dependency was omitted");
  const auto fusion = test_value(g.fusion_candidates());
  require(fusion.size() == 1 && fusion[0].producer == 0 && fusion[0].consumer == 1,
          "fusion candidates must be adjacent low-register RAW pairs");
  const std::array details{0u};
  const auto text = test_value(g.mermaid(details));
  require(text.starts_with("flowchart TD\n"), "missing Mermaid header");
  for (const auto* expected : {"producer_shader", "grid=(3,2,1)", "GRF=45", "B1",
                               "vkCmdPipelineBarrier2", "fusion", "&quot;quoted&quot;"})
    require(text.find(expected) != text.npos, "Mermaid omitted metadata or escaping");
  auto unsynchronized = g;
  unsynchronized.commands.erase(unsynchronized.commands.begin()+1);
  require(test_value(unsynchronized.dependencies()).front().barrier_command == DispatchGraph::no_barrier,
          "export invented a synchronization barrier");
  g.dispatches[1].indirect_buffer = 9;
  g.dispatches[1].indirect_offset = 12;
  require(test_value(g.mermaid(details)).find("indirect B9+12") != text.npos,
          "indirect GPU arguments were rendered as a fabricated direct grid");

  auto interleaved = fixture();
  interleaved.scopes.push_back({"other block",1,-1,1});
  interleaved.dispatches.push_back({"side A","side_shader",1,12,{1,1,1},{{3,3,16,true}}});
  interleaved.dispatches.push_back({"side B","side_shader",1,12,{1,1,1},{{4,3,16,true}}});
  interleaved.commands = {{false,0},barrier(),{false,3},barrier("unrelated middle barrier"),
                          {false,4},barrier(),{false,1},barrier(),{false,2}};
  require(test_value(interleaved.mermaid(details)).find("unrelated middle barrier") == text.npos,
          "focused view included a barrier belonging only to omitted dispatches");
  auto versioned = fixture();
  versioned.scopes.push_back({"other block",1,-1,1});
  versioned.dispatches[0].scope = versioned.dispatches[2].scope = 1;
  versioned.dispatches.push_back(versioned.dispatches[1]);
  versioned.commands.push_back({false,3});
  const auto versions = test_value(versioned.mermaid(details));
  require(versions.find("B1 from D0") != text.npos && versions.find("B1 from D2") != text.npos,
          "external buffer reuse lost its actual producer version");
}
void test_actual_recording_order() {
  auto ctx = test_value(VkDeviceContext::create(false));
  const auto x = test_value(kernel_upload<float>(ctx, std::array{1.0f,2.0f,3.0f,4.0f}));
  const auto a = test_value(kernel_buffer(ctx,16)), b = test_value(kernel_buffer(ctx,16)), c = test_value(kernel_buffer(ctx,16));
  auto batch = test_value(KernelBatch::create(ctx));
  test_ok(batch.set_scope({"test block",0,-1,0}));
  auto add = [&](const char* name, const Buffer& input, const Buffer& out) {
    test_ok(batch.add(name,"block_ops",{1,4,1,1,6},{1,1,1},{{0,input},{1,x},{3,out,true}}));
  };
  add("A",x,a); add("C depends on A",a,c); add("B independent",x,b);
  test_ok(batch.prepare(0,true));
  const auto& graph = (*test_value(batch.recorded_graph()));
  std::vector<uint32_t> ids;
  size_t barriers = 0;
  for (const auto& cmd : graph.commands) {
    if (cmd.is_barrier) ++barriers;
    else ids.push_back(cmd.dispatch);
  }
  require(ids == std::vector<uint32_t>({0,2,1}), "trace used add order instead of recorded order");
  require(barriers == batch.compute_barriers()+2, "entry or host readback barrier was omitted");
  require(graph.commands.front().barrier.srcStageMask == VK_PIPELINE_STAGE_2_COMPUTE_SHADER_BIT &&
          graph.commands.back().barrier.dstStageMask == VK_PIPELINE_STAGE_2_HOST_BIT &&
          graph.commands.back().barrier.dstAccessMask == VK_ACCESS_2_HOST_READ_BIT,
          "trace changed the actual recurrent-state or host-readback barrier masks");
  const std::array details{1u};
  const auto text = test_value(graph.mermaid(details));
  require(text.find("previous submission / recurrent state") != text.npos &&
          text.find("host readback") != text.npos,
          "Mermaid omitted the command-buffer boundary barriers");
  require(graph.dispatches[0].registers > 0 && graph.dispatches[0].shader == "block_ops",
          "trace did not retain actual pipeline statistics");
}
}
bool run_dispatch_graph_tests() {
  test_dependencies_and_rendering();
  test_actual_recording_order();
  std::cout << "PASS dispatch_graph dependencies, recording order, indirect arguments, fusion\n";
  return true;
}
}

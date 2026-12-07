#include "moe_dispatch_status.hpp"
#include "model_runner.hpp"
#include "model_cli.hpp"
#include "model_chat.hpp"
#include "model_chat_draft.hpp"
#include "kernel_alias.hpp"
#include "model_hotspots.hpp"
#include "model_sampler.hpp"
#include "model_ngram.hpp"
#include "safetensors.hpp"
#include "mtp_reference.hpp"
#include "mtp_gpu.hpp"
#include "model_sampling.hpp"
#include "non_moe_gpu.hpp"
#include "moe_reference.hpp"
#include "nvfp4_gpu.hpp"
#include "nvfp4_moe_reference.hpp"
#include "nvfp4_test_fixture.hpp"
#include "vk_buffer.hpp"
#include "vk_pipeline.hpp"
#include <algorithm>
#include <cmath>
#include <iostream>
#include <limits>
#include <string>
#include <vector>
#include <cstdlib>
#include <cstring>

namespace zero { bool run_status_tests(); bool q4k_codec_tests(); bool nvfp4_codec_tests(); bool nvfp4_gpu_tests(); bool xmx_nvfp4_tests(); bool nvfp4_moe_reference_tests(); bool run_moe_reference_tests(); bool run_gguf_tests(); bool run_gguf_import_tests(); void run_vk_device_tests(); void run_vk_buffer_tests(); }
namespace zero { void vk_pipeline_test(const ComputePipeline&, uint32_t expected_width); }
namespace zero { bool run_fused_depth_tests(); bool run_fused_qkv_tests(); bool run_fused_output_tests(); bool run_fused_loop_tests(); }
namespace zero { bool run_fused_boundary_tests(); bool run_fused_router_tests(); }
namespace zero { bool run_model_moe_compact_tests(); }
namespace zero { bool run_vk_subgroup_tests(); }
namespace zero { bool run_loop_decode_tests(); }
namespace zero { bool run_fused_head_tests(); bool run_attention_projection_tests(); bool run_loop_down_tests(); bool run_loop_down_benchmark(); bool run_loop_down_counter_profile(); }
namespace zero { bool run_fused_moe_down_tests(); }
namespace zero { bool run_embedding_norm_tests(); }
namespace zero { bool run_fused_gqa_decode_tests(); }
namespace zero { bool run_boundary_route_tests(); bool run_boundary_loop_tests(); bool run_depth_loop_tests(); }
namespace zero { bool run_kernel_profile_tests(); }

namespace {
using namespace zero;
Status check_hardware_errors() {
  run_vk_device_tests();
  run_vk_buffer_tests();
  ZERO_ASSIGN(ctx,VkDeviceContext::create(false));
  ZERO_ASSIGN(pipeline,ComputePipeline::create(ctx,"build/q4k_decode_test.spv",PipelineSpec{}));
  vk_pipeline_test(pipeline,8);
  return {};
}

Status vk_check(VkResult result, const char* call) {
  if (result != VK_SUCCESS)
    return failure(std::string(call) + " returned " + std::to_string(result), ErrorCode::vulkan);
  return {};
}

Result<bool> check_phase_fixture(uint32_t batch, Nvfp4MoeShape shape, uint32_t expert_stride,
                         bool zero_input = false, Nvfp4CacheMode cache = Nvfp4CacheMode::cold) {
  ZERO_ASSIGN(fixture, make_nvfp4_moe_fixture(4, shape));
  fixture.batch = batch;
  fixture.input.assign(batch * shape.hidden, 0.0f);
  std::ranges::fill(fixture.router_weight, 0.0f);
  if (!zero_input) {
    // Token-specific router channels keep Top8 rankings stable while the
    // remaining channels vary the projections for each token.
    for (uint32_t token = 0; token < batch; ++token) {
      auto* x = fixture.input.data() + token * shape.hidden;
      x[token] = 1.0f + 0.125f * float(token);
      for (uint32_t k = batch; k < shape.hidden; ++k)
        x[k] = 0.013f * float(int((k * 7u + token * 3u) % 17u) - 8);
      for (uint32_t e = token * expert_stride; e < token * expert_stride + 8u; ++e)
        fixture.router_weight[e * shape.hidden + token] =
            0.16f + 0.01f * float((e + 5u * token) % 8u);
    }
  }
  ZERO_CHECK(nvfp4_route_reference(fixture, fixture.routed_experts, fixture.route_weights));
  const uint32_t unique = nvfp4_distinct_experts(fixture);
  if (unique != 8u + (batch - 1u) * std::min(expert_stride, 8u))
    return failure("unexpected phased fixture expert coverage", ErrorCode::validation);

  // Vary the scale bytes across rows and K blocks to break the codec
  // fixture's eight-row repetition and expose misplaced output tiles.
  auto vary_blocks = [](std::vector<uint8_t>& weights, uint32_t blocks_per_row) {
    for (size_t block = 0; block < weights.size() / 36u; ++block)
      for (size_t group = 0; group < 4; ++group) {
        auto& scale = weights[block * 36u + group];
        const int shift=1+int((block/blocks_per_row+3u*block+group)%11u<5u);
        scale=test_nvfp4_scale_shift(scale,-shift);
      }
  };
  vary_blocks(fixture.gate_up, shape.hidden / 64u);
  vary_blocks(fixture.down, shape.intermediate / 64u);

  // Encode the outer Gate scale in both Gate/Up rows before SwiGLU; the
  // independent reference applies only the Down scale after the nonlinearity.
  auto reference = fixture;
  std::vector<float> gate_scale(shape.experts), down_scale(shape.experts);
  const size_t down_stride = fixture.down.size() / shape.experts;
  const size_t gate_stride = fixture.gate_up.size() / shape.experts;
  for (uint32_t e = 0; e < shape.experts; ++e) {
    const int gate_shift = int(e % 3u) - 1, down_shift = int(e / 3u % 3u) - 1;
    gate_scale[e] = std::ldexp(1.0f, gate_shift);
    down_scale[e] = std::ldexp(1.0f, down_shift);
    for(size_t block=e*gate_stride;block<(e+1u)*gate_stride;block+=36u)
      for(size_t group=0;group<4;++group)
        reference.gate_up[block+group]=test_nvfp4_scale_shift(reference.gate_up[block+group],gate_shift);
    for (size_t block = e * down_stride; block < (e + 1u) * down_stride; block += 36u)
      for (size_t group = 0; group < 4; ++group)
        reference.down[block+group]=test_nvfp4_scale_shift(reference.down[block+group],down_shift);
  }
  std::vector<float> expected;
  ZERO_CHECK(nvfp4_moe_reference(reference, expected));
  const Nvfp4GpuInputs inputs{fixture.input, fixture.norm_weight, fixture.router_weight,
                            gate_scale, down_scale, fixture.gate_up, fixture.down};
  ZERO_ASSIGN(gpu, Nvfp4Gpu::create({batch, shape.hidden, shape.intermediate, shape.experts, 1}, inputs,
               true, false, true, cache));
  ZERO_ASSIGN(diagnostics, gpu.phase_diagnostics());
  ZERO_CHECK(gpu.dispatch(0));
  const auto actual = gpu.output();
  if (actual.size() != expected.size()) return failure("phased output size mismatch", ErrorCode::validation);
  const bool routes_match = std::ranges::equal(gpu.routed_experts(), fixture.routed_experts);
  float error = 0.0f, peak = 0.0f;
  double relative_l2 = 0.0;
  bool token_peaks_match = true;
  for (uint32_t token = 0; token < batch; ++token) {
    float token_peak = 0.0f;
    double squared_error = 0.0, norm = 0.0;
    for (size_t i = token * shape.hidden; i < (token + 1u) * shape.hidden; ++i) {
      if (!std::isfinite(actual[i]) || !std::isfinite(expected[i]))
        return failure("nonfinite phased output at index " + std::to_string(i), ErrorCode::validation);
      const double delta = double(actual[i]) - expected[i];
      error = std::max(error, float(std::abs(delta)));
      token_peak = std::max(token_peak, std::abs(actual[i]));
      squared_error += delta * delta;
      norm += double(expected[i]) * expected[i];
    }
    peak = std::max(peak, token_peak);
    token_peaks_match &= zero_input ? token_peak == 0.0f : token_peak > 0.0f;
    const double token_l2 = norm > 0.0 ? std::sqrt(squared_error / norm)
        : (zero_input && squared_error == 0.0 ? 0.0 : std::numeric_limits<double>::infinity());
    relative_l2 = std::max(relative_l2, token_l2);
  }
  std::cout << "xmx_phases synthetic M=" << batch << " U=" << unique
            << " zero_input=" << zero_input << " max_abs_err=" << error
            << " max_token_relative_l2=" << relative_l2 << " peak=" << peak
            << " routes_match=" << routes_match << " phase_registers=" << diagnostics[0].registers
            << ',' << diagnostics[1].registers << ',' << diagnostics[2].registers << '\n';
  return routes_match && token_peaks_match && error < 1e-2f && relative_l2 < 0.02;
}

Result<bool> xmx_phase_tests() {
  ZERO_ASSIGN(passed, check_phase_fixture(4, {64, 64, 8, 8}, 0, true));
  { ZERO_ASSIGN(ok, check_phase_fixture(1, {64, 128, 8, 8}, 0)); passed &= ok; }
  { ZERO_ASSIGN(ok, check_phase_fixture(2, {128, 64, 13, 8}, 3)); passed &= ok; }
  { ZERO_ASSIGN(ok, check_phase_fixture(3, {128, 192, 16, 8}, 3)); passed &= ok; }
  { ZERO_ASSIGN(ok, check_phase_fixture(4, {128, 64, 32, 8}, 8)); passed &= ok; }
  { ZERO_ASSIGN(ok, check_phase_fixture(4, {128, 192, 16, 8}, 2)); passed &= ok; }  // U=14 with shared experts.
  // A second recording in the same submission must clear Down's atomic sums.
  { ZERO_ASSIGN(ok, check_phase_fixture(4, {128, 192, 16, 8}, 2, false, Nvfp4CacheMode::warm)); passed &= ok; }
  // The fourth token selects experts 120–127 in the last Route workgroup.
  { ZERO_ASSIGN(ok, check_phase_fixture(4, {128, 64, 128, 8}, 40)); passed &= ok; }
  // The full XMX tile covers shared experts and the last of 64 disjoint slots.
  // The two shapes also exercise both Down split-K panel counts.
  { ZERO_ASSIGN(ok, check_phase_fixture(6, {128, 128, 24, 8}, 2, false, Nvfp4CacheMode::warm)); passed &= ok; }
  { ZERO_ASSIGN(ok, check_phase_fixture(8, {128, 64, 16, 8}, 1)); passed &= ok; }
  { ZERO_ASSIGN(ok, check_phase_fixture(8, {128, 128, 64, 8}, 8)); passed &= ok; }
  return passed;
}

PipelineSpec selected_spec() {
  if (std::getenv("ZERO_TRIAGE_SMALL")) return PipelineSpec{1,32,8,2};
  return PipelineSpec{};
}
struct Harness {
  VkDeviceContext ctx; ComputePipeline pipe; VkCommandPool pool{}; VkDescriptorPool dp{};
  Buffer input,norm,router,gate,up,down,scales; std::vector<Buffer> handoff,output,state,routing; std::vector<VkDescriptorSet> sets;
  bool pending = false;
  static Result<std::unique_ptr<Harness>> create(uint32_t n) {
    if (!n || n > UINT32_MAX / 12u) return failure("invalid stress iteration count");
    auto harness = std::unique_ptr<Harness>(new Harness);
    ZERO_CHECK(harness->initialize(n));
    return harness;
  }
  Status initialize(uint32_t n) {
    ZERO_ASSIGN(context, VkDeviceContext::create());
    ctx = std::move(context);
    const auto spec = selected_spec();
    ZERO_ASSIGN(pipeline, ComputePipeline::create(ctx, "build/moe_megakernel.spv", spec));
    pipe = std::move(pipeline);
    ZERO_ASSIGN(input_buffer, Buffer::create(ctx, spec.batch_m*spec.hidden*sizeof(float), VK_BUFFER_USAGE_STORAGE_BUFFER_BIT));
    input = std::move(input_buffer);
    ZERO_ASSIGN(norm_buffer, Buffer::create(ctx, spec.hidden*sizeof(float), VK_BUFFER_USAGE_STORAGE_BUFFER_BIT));
    norm = std::move(norm_buffer);
    ZERO_ASSIGN(router_buffer, Buffer::create(ctx, spec.experts*spec.hidden*sizeof(float), VK_BUFFER_USAGE_STORAGE_BUFFER_BIT));
    router = std::move(router_buffer);
    ZERO_ASSIGN(gate_buffer, Buffer::create(ctx, spec.experts*spec.intermediate*((spec.hidden+255)/256)*144, VK_BUFFER_USAGE_STORAGE_BUFFER_BIT));
    gate = std::move(gate_buffer);
    ZERO_ASSIGN(up_buffer, Buffer::create(ctx, spec.experts*spec.intermediate*((spec.hidden+255)/256)*144, VK_BUFFER_USAGE_STORAGE_BUFFER_BIT));
    up = std::move(up_buffer);
    ZERO_ASSIGN(down_buffer, Buffer::create(ctx, spec.experts*spec.hidden*((spec.intermediate+255)/256)*144, VK_BUFFER_USAGE_STORAGE_BUFFER_BIT));
    down = std::move(down_buffer);
    ZERO_ASSIGN(scale_buffer, Buffer::create(ctx, spec.experts*sizeof(float), VK_BUFFER_USAGE_STORAGE_BUFFER_BIT));
    scales = std::move(scale_buffer);
    std::fill_n(scales.data<float>(),spec.experts,1.0f);
    std::fill(norm.data<float>(),norm.data<float>()+selected_spec().hidden,1.0f);
    if (!std::getenv("ZERO_TRIAGE_SMALL")) {
      auto f=make_fixture(4,2); f.norm.assign(2048,1.0f);
      std::memcpy(input.mapped(),f.input.data(),f.input.size()*sizeof(float));
      std::memcpy(router.mapped(),f.router.data(),f.router.size()*sizeof(float));
      std::memcpy(gate.mapped(),f.gate_q4k.data(),f.gate_q4k.size()*sizeof(float));
      std::memcpy(up.mapped(),f.up_q4k.data(),f.up_q4k.size()*sizeof(float));
      std::memcpy(down.mapped(),f.down_q4k.data(),f.down_q4k.size()*sizeof(float));
    }
    VkCommandPoolCreateInfo ci{VK_STRUCTURE_TYPE_COMMAND_POOL_CREATE_INFO}; ci.queueFamilyIndex=ctx.queue_family(); ci.flags=VK_COMMAND_POOL_CREATE_RESET_COMMAND_BUFFER_BIT; ZERO_CHECK(vk_check(vkCreateCommandPool(ctx.device(),&ci,nullptr,&pool), "command pool"));
    VkDescriptorPoolSize ps{VK_DESCRIPTOR_TYPE_STORAGE_BUFFER,n*12}; VkDescriptorPoolCreateInfo di{VK_STRUCTURE_TYPE_DESCRIPTOR_POOL_CREATE_INFO};di.maxSets=n;di.poolSizeCount=1;di.pPoolSizes=&ps;ZERO_CHECK(vk_check(vkCreateDescriptorPool(ctx.device(),&di,nullptr,&dp), "descriptor pool"));
    if (std::getenv("ZERO_TRIAGE_SMALL")){std::memset(input.mapped(),0,input.size());std::memset(router.mapped(),0,router.size());std::memset(gate.mapped(),0,gate.size());std::memset(up.mapped(),0,up.size());std::memset(down.mapped(),0,down.size());}
    for(uint32_t i=0;i<n;++i){
      ZERO_ASSIGN(routes,Buffer::create(ctx,size_t(spec.batch_m)*(16+spec.hidden)*sizeof(uint32_t),
                                        VK_BUFFER_USAGE_STORAGE_BUFFER_BIT));
      routing.push_back(std::move(routes));
      ZERO_ASSIGN(handoff_buffer, Buffer::create(ctx,spec.batch_m*8*spec.intermediate*2,VK_BUFFER_USAGE_STORAGE_BUFFER_BIT));
      handoff.push_back(std::move(handoff_buffer));
      ZERO_ASSIGN(output_buffer, Buffer::create(ctx,spec.batch_m*spec.hidden*sizeof(float),VK_BUFFER_USAGE_STORAGE_BUFFER_BIT));
      output.push_back(std::move(output_buffer));
      ZERO_ASSIGN(state_buffer, Buffer::create(ctx,16,VK_BUFFER_USAGE_STORAGE_BUFFER_BIT|VK_BUFFER_USAGE_TRANSFER_DST_BIT));
      state.push_back(std::move(state_buffer));std::memset(handoff.back().mapped(),0,handoff.back().size());std::memset(output.back().mapped(),0,output.back().size());std::memset(state.back().mapped(),0,state.back().size());}
    std::vector<VkDescriptorSetLayout> ls(n,pipe.descriptor_set_layout());VkDescriptorSetAllocateInfo ai{VK_STRUCTURE_TYPE_DESCRIPTOR_SET_ALLOCATE_INFO};ai.descriptorPool=dp;ai.descriptorSetCount=n;ai.pSetLayouts=ls.data();sets.resize(n);ZERO_CHECK(vk_check(vkAllocateDescriptorSets(ctx.device(),&ai,sets.data()), "descriptor sets"));
    for(uint32_t i=0;i<n;++i){
      VkDescriptorBufferInfo buffers[12]={{input.handle(),0,input.size()},{norm.handle(),0,norm.size()},
          {router.handle(),0,router.size()},{gate.handle(),0,gate.size()},{up.handle(),0,up.size()},
          {down.handle(),0,down.size()},{handoff[i].handle(),0,handoff[i].size()},
          {output[i].handle(),0,output[i].size()},{state[i].handle(),0,state[i].size()},
          {routing[i].handle(),0,routing[i].size()},{scales.handle(),0,scales.size()},
          {scales.handle(),0,scales.size()}};
      VkWriteDescriptorSet writes[12]{};
      for(uint32_t j=0;j<12;++j){
        writes[j].sType=VK_STRUCTURE_TYPE_WRITE_DESCRIPTOR_SET;writes[j].dstSet=sets[i];
        writes[j].dstBinding=j;writes[j].descriptorCount=1;
        writes[j].descriptorType=VK_DESCRIPTOR_TYPE_STORAGE_BUFFER;writes[j].pBufferInfo=&buffers[j];
      }
      vkUpdateDescriptorSets(ctx.device(),12,writes,0,nullptr);
    }
    return {};
  }
  ~Harness(){if(pending)vkDeviceWaitIdle(ctx.device());if(dp)vkDestroyDescriptorPool(ctx.device(),dp,nullptr);if(pool)vkDestroyCommandPool(ctx.device(),pool,nullptr);}
};
}

static Result<int> barrier_stress(uint32_t n){
  if (!n) return failure("stress iterations must be positive");
  if (n >= 100 && !std::getenv("ZERO_TRIAGE_SMALL") && setenv("ZERO_TRIAGE_SMALL","1",1) != 0)
    return failure("could not configure small stress fixture", ErrorCode::io);
  ZERO_ASSIGN(harness, Harness::create(n));
  auto& h = *harness; std::vector<VkCommandBuffer> cmds(n); VkCommandBufferAllocateInfo ai{VK_STRUCTURE_TYPE_COMMAND_BUFFER_ALLOCATE_INFO}; ai.commandPool=h.pool; ai.level=VK_COMMAND_BUFFER_LEVEL_PRIMARY; ai.commandBufferCount=n; ZERO_CHECK(vk_check(vkAllocateCommandBuffers(h.ctx.device(),&ai,cmds.data()), "command buffers"));
  for(uint32_t i=0;i<n;++i){
    *h.state[i].data<uint32_t>()=0; *reinterpret_cast<uint32_t*>(static_cast<char*>(h.state[i].mapped())+4)=0;
    VkCommandBufferBeginInfo bi{VK_STRUCTURE_TYPE_COMMAND_BUFFER_BEGIN_INFO}; ZERO_CHECK(vk_check(vkBeginCommandBuffer(cmds[i],&bi), "begin"));
    vkCmdBindPipeline(cmds[i],VK_PIPELINE_BIND_POINT_COMPUTE,h.pipe.pipeline()); vkCmdBindDescriptorSets(cmds[i],VK_PIPELINE_BIND_POINT_COMPUTE,h.pipe.layout(),0,1,&h.sets[i],0,nullptr); ZERO_CHECK(h.pipe.dispatch(cmds[i],2));
    publish_moe_readback(cmds[i]);
    ZERO_CHECK(vk_check(vkEndCommandBuffer(cmds[i]), "end"));
    ZERO_CHECK(h.ctx.validation_status());
    VkSubmitInfo submit{VK_STRUCTURE_TYPE_SUBMIT_INFO}; submit.commandBufferCount=1; submit.pCommandBuffers=&cmds[i]; ZERO_CHECK(vk_check(vkQueueSubmit(h.ctx.queue(),1,&submit,VK_NULL_HANDLE), "queue submit")); h.pending = true; if ((i & 3u)==3u) ZERO_CHECK(vk_check(vkQueueWaitIdle(h.ctx.queue()), "queue chunk idle"));
  }
  ZERO_CHECK(vk_check(vkDeviceWaitIdle(h.ctx.device()), "queue idle")); h.pending = false;
  ZERO_CHECK(h.ctx.validation_status());
  const auto spec=selected_spec();
  for (const auto& status : h.state)
    ZERO_CHECK(check_scalar_completion(std::span<const uint32_t,4>(status.data<uint32_t>(),4),2,
        uint64_t(spec.batch_m)*8*spec.intermediate,uint64_t(spec.batch_m)*spec.hidden));
  for(uint32_t i=0;i<n;++i)for(uint32_t j=0;j<h.output[i].size()/sizeof(float);++j)if(!std::isfinite(h.output[i].data<float>()[j]))return failure("non-finite output", ErrorCode::validation);
  if (!std::getenv("ZERO_TRIAGE_SMALL")) { auto f=make_fixture(4,2); std::vector<float> expected; moe_reference(f,expected); std::vector<float> actual(h.output[0].data<float>(),h.output[0].data<float>()+expected.size()); float err=max_abs_error(actual,expected); if(err>=1e-2f) return failure("GPU/CPU max_abs_err="+std::to_string(err)+" actual0="+std::to_string(actual[0])+" expected0="+std::to_string(expected[0])+" breadcrumb="+std::to_string(h.state[0].data<uint32_t>()[0])+" arrivals="+std::to_string(h.state[0].data<uint32_t>()[1])+" down_claimed="+std::to_string(h.state[0].data<uint32_t>()[3])+" route0="+std::to_string(h.routing[0].data<uint32_t>()[0])+" route_w0="+std::to_string(reinterpret_cast<float*>(h.routing[0].data<uint32_t>())[32])+" handoff0="+std::to_string(h.handoff[0].data<uint16_t>()[0]), ErrorCode::validation); std::cout<<"max_abs_err="<<err<<" U="<<distinct_experts(f)<<'\n'; }
  std::cout<<"PASS barrier_stress iterations="<<n<<" grid_workgroups=2\n"; return 0;
}
namespace zero {
bool nvfp4_xmx_megakernel_test();
bool xmx_int8_tests();
bool run_tokenizer_tests();
bool run_q8_codec_tests();
bool run_block_reference_tests();
bool run_model_moe_tests();
bool run_tokenizer_model_test(const std::string& path);
}

namespace {
Result<int> run_impl(int argc, char** argv) {
  const std::string gate = argc > 1 ? argv[1] : "all";
    if (gate == "dispatch_graph") return zero::run_dispatch_graph_tests() ? 0 : 1;
    if (gate == "profile_schedule") return zero::run_kernel_profile_tests() ? 0 : 1;
    if (gate == "fused_depth") return zero::run_fused_depth_tests() ? 0 : 1;
    if (gate == "fused_qkv") return zero::run_fused_qkv_tests() ? 0 : 1;
    if (gate == "fused_output") return zero::run_fused_output_tests() ? 0 : 1;
    if (gate == "fused_loop") return zero::run_fused_loop_tests() ? 0 : 1;
    if (gate == "moe_compact") return zero::run_model_moe_compact_tests() ? 0 : 1;
    if (gate == "vk_subgroup") return zero::run_vk_subgroup_tests() ? 0 : 1;
    if (gate == "fused_boundary") return zero::run_fused_boundary_tests() ? 0 : 1;
    if (gate == "fused_router") return zero::run_fused_router_tests() ? 0 : 1;
    if (gate == "fused_head") return zero::run_fused_head_tests() ? 0 : 1;
    if (gate == "fused_projections") return zero::run_attention_projection_tests() ? 0 : 1;
    if (gate == "loop_down_qkv") return zero::run_loop_down_tests() ? 0 : 1;
    if (gate == "loop_down_bench") return zero::run_loop_down_benchmark() ? 0 : 1;
    if (gate == "loop_down_counters") return zero::run_loop_down_counter_profile() ? 0 : 1;
    if (gate == "loop_decode") return zero::run_loop_decode_tests() ? 0 : 1;
    if (gate == "fused_moe_down") return zero::run_fused_moe_down_tests() ? 0 : 1;
    if (gate == "embedding_norm") return zero::run_embedding_norm_tests() ? 0 : 1;
    if (gate == "fused_gqa_decode") return zero::run_fused_gqa_decode_tests() ? 0 : 1;
    if (gate == "boundary_route") return zero::run_boundary_route_tests() ? 0 : 1;
    if (gate == "boundary_loop") return zero::run_boundary_loop_tests() ? 0 : 1;
    if (gate == "depth_loop") return zero::run_depth_loop_tests() ? 0 : 1;
    if (gate == "tokenizer") {
      if (argc == 2) return zero::run_tokenizer_tests() ? 0 : 1;
      if (argc != 4 || std::string_view(argv[2]) != "--model")
        return failure("usage: engine_tests tokenizer [--model FILE]");
      return zero::run_tokenizer_model_test(argv[3]) ? 0 : 1;
    }
    if (gate == "--xmx-phases") {
      if (argc == 2) {
        ZERO_ASSIGN(passed, xmx_phase_tests());
        return passed ? 0 : 1;
      }
      if (argc != 4 || std::string(argv[2]) != "--model")
        return failure("usage: engine_tests --xmx-phases [--model FILE]");
      const int first = zero::run_real_nvfp4(argv[3], 0, true, false, 0, true);
      const int second = zero::run_real_nvfp4(argv[3], 6, true, false, 0, true);
      return first || second;
    }
    if (gate == "--xmx") {
      if (argc == 2) return zero::nvfp4_xmx_megakernel_test() ? 0 : 1;
      if (argc != 4 || std::string(argv[2]) != "--model")
        return failure("usage: engine_tests --xmx [--model FILE]");
      const int first = zero::run_real_nvfp4(argv[3], 0, true, false);
      const int second = zero::run_real_nvfp4(argv[3], 6, true, false);
      return first || second;
    }
    if (gate == "q8_codec") return zero::run_q8_codec_tests() ? 0 : 1;
    if (gate == "block_reference") return zero::run_block_reference_tests() ? 0 : 1;
    if (gate == "model_runner") return zero::run_model_runner_tests() ? 0 : 1;
    if (gate == "model_speculative") return zero::run_model_speculative_tests() ? 0 : 1;
    if (gate == "model_sampling") return zero::run_model_sampling_tests() ? 0 : 1;
    if (gate == "model_ngram") return zero::run_model_ngram_tests() ? 0 : 1;
    if (gate == "inkling_moe") return zero::run_model_moe_tests() ? 0 : 1;
    if (gate == "model_cli") return zero::run_model_cli_tests() ? 0 : 1;
    if (gate == "model_chat") return zero::run_model_chat_tests() ? 0 : 1;
    if (gate == "model_hotspots") return zero::run_model_hotspots_tests() ? 0 : 1;
    if (gate == "gpu_sampler") return zero::run_gpu_sampler_tests() ? 0 : 1;
    if (gate == "safetensors") return zero::run_safetensors_tests() ? 0 : 1;
    if (gate == "mtp_model") return zero::run_mtp_model_tests() ? 0 : 1;
    if (gate == "mtp_reference") return zero::run_mtp_reference_tests() ? 0 : 1;
    if (gate == "mtp_gpu") return zero::run_mtp_gpu_tests() ? 0 : 1;
    if (gate == "mtp_dense") return zero::run_mtp_dense_tests() ? 0 : 1;
    if (gate == "mtp_ops") return zero::run_mtp_ops_tests() ? 0 : 1;
    if (gate == "mtp_qk") return zero::run_mtp_qk_tests() ? 0 : 1;
    if (gate == "mtp_attention") return zero::run_mtp_attention_tests() ? 0 : 1;
    if (gate == "mtp_markov") return zero::run_mtp_markov_tests() ? 0 : 1;
    if (gate == "model_multi_turn") return zero::run_model_multi_turn_tests() ? 0 : 1;
    if (gate == "model_mtp") return zero::run_model_mtp_tests() ? 0 : 1;
    if (gate == "model_chat_draft") return zero::run_model_chat_draft_tests() ? 0 : 1;
    if (gate == "kernel_alias") return zero::run_kernel_alias_tests() ? 0 : 1;
    if (gate == "non_moe") return zero::run_non_moe_tests() ? 0 : 1;
    if (gate == "q4k_decode") return zero::q4k_codec_tests() ? 0 : 1;
    if (gate == "nvfp4_decode") return zero::nvfp4_codec_tests() && zero::nvfp4_gpu_tests() ? 0 : 1;
    if (gate == "xmx_nvfp4") return zero::xmx_nvfp4_tests() ? 0 : 1;
    if (gate == "xmx_int8") return zero::xmx_int8_tests() ? 0 : 1;
    if (gate == "nvfp4_reference") return zero::nvfp4_moe_reference_tests() ? 0 : 1;
    if (gate == "fixtures") return zero::run_moe_reference_tests() ? 0 : 1;
    if (gate == "gguf") return zero::run_gguf_tests() && zero::run_gguf_import_tests() ? 0 : 1;
    if (gate == "hardware") {
      ZERO_CHECK(check_hardware_errors());
      std::cout << "PASS hardware\n";
      return 0;
    }
    if (gate == "barrier_stress") {
      uint32_t iterations = 10;
      if (argc != 2 && (argc != 4 || std::string_view(argv[2]) != "--iterations"))
        return failure("usage: engine_tests barrier_stress [--iterations N]");
      if (argc == 4) {
        ZERO_ASSIGN(count, parse_number<uint32_t>(argv[3], "--iterations"));
        iterations = count;
      }
      return barrier_stress(iterations);
    }
    if (gate != "all") return failure("unknown test gate");
    ZERO_CHECK(check_hardware_errors());
    const bool passed = zero::q4k_codec_tests() && zero::nvfp4_codec_tests() && zero::nvfp4_gpu_tests() &&
           zero::xmx_nvfp4_tests() && zero::nvfp4_moe_reference_tests() &&
           zero::run_moe_reference_tests() && zero::run_gguf_tests() && zero::run_tokenizer_tests() &&
           zero::run_gguf_import_tests();
    if (!passed) return 1;
    return barrier_stress(1);
}
}
int main(int argc, char** argv) {
  if (!zero::run_status_tests()) return 1;
  const auto result = run_impl(argc, argv);
  if (result) return *result;
  const std::string_view gate = argc > 1 ? argv[1] : "all";
  std::cerr << "FAIL " << gate << ": " << result.error().message << '\n';
  return 1;
}

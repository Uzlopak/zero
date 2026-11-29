#include "model_runner.hpp"
#include "model_cli.hpp"
#include "model_ngram.hpp"
#include "model_sampling.hpp"
#include "non_moe_gpu.hpp"
#include "moe_reference.hpp"
#include "nvfp4_gpu.hpp"
#include "nvfp4_moe_reference.hpp"
#include "vk_buffer.hpp"
#include "vk_pipeline.hpp"
#include <algorithm>
#include <cmath>
#include <exception>
#include <iostream>
#include <limits>
#include <stdexcept>
#include <string>
#include <vector>
#include <cstdlib>
#include <cstring>

namespace zero { bool q4k_codec_tests(); bool nvfp4_codec_tests(); bool nvfp4_gpu_tests(); bool xmx_nvfp4_tests(); bool nvfp4_moe_reference_tests(); bool run_moe_reference_tests(); bool run_gguf_tests(); bool run_gguf_import_tests(); void run_vk_device_tests(); void run_vk_buffer_tests(); }
namespace zero { bool run_fused_depth_tests(); bool run_fused_qkv_tests(); bool run_fused_output_tests(); bool run_fused_loop_tests(); }
namespace zero { bool run_fused_boundary_tests(); bool run_fused_router_tests(); }
namespace zero { bool run_fused_head_tests(); bool run_attention_projection_tests(); bool run_loop_down_tests(); }
namespace zero { bool run_fused_moe_down_tests(); }
namespace zero { bool run_embedding_norm_tests(); }
namespace zero { bool run_fused_gqa_decode_tests(); }
namespace zero { bool run_boundary_route_tests(); bool run_boundary_loop_tests(); bool run_depth_loop_tests(); }
namespace zero { bool run_kernel_profile_tests(); }

namespace {
using namespace zero;

bool check_phase_fixture(uint32_t batch, Nvfp4MoeShape shape, uint32_t expert_stride,
                         bool zero_input = false, Nvfp4CacheMode cache = Nvfp4CacheMode::cold) {
  auto fixture = make_nvfp4_moe_fixture(4, shape);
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
  nvfp4_route_reference(fixture, fixture.routed_experts, fixture.route_weights);
  const uint32_t unique = nvfp4_distinct_experts(fixture);
  if (unique != 8u + (batch - 1u) * std::min(expert_stride, 8u))
    throw std::runtime_error("unexpected phased fixture expert coverage");

  // Vary the scale bytes across rows and K blocks to break the codec
  // fixture's eight-row repetition and expose misplaced output tiles.
  auto vary_blocks = [](std::vector<uint8_t>& weights, uint32_t blocks_per_row) {
    for (size_t block = 0; block < weights.size() / 36u; ++block)
      for (size_t group = 0; group < 4; ++group)
        weights[block * 36u + group] -=
            1u + ((block / blocks_per_row + 3u * block + group) % 11u < 5u);
  };
  vary_blocks(fixture.gate_up, shape.hidden / 64u);
  vary_blocks(fixture.down, shape.intermediate / 64u);

  // Down is linear, so its CPU reference can encode the product of the two
  // external power-of-two scales in the Down exponents, after SwiGLU.
  auto reference = fixture;
  std::vector<float> gate_scale(shape.experts), down_scale(shape.experts);
  const size_t down_stride = fixture.down.size() / shape.experts;
  for (uint32_t e = 0; e < shape.experts; ++e) {
    const int gate_shift = int(e % 3u) - 1, down_shift = int(e / 3u % 3u) - 1;
    gate_scale[e] = std::ldexp(1.0f, gate_shift);
    down_scale[e] = std::ldexp(1.0f, down_shift);
    for (size_t block = e * down_stride; block < (e + 1u) * down_stride; block += 36u)
      for (size_t group = 0; group < 4; ++group)
        reference.down[block + group] += gate_shift + down_shift;
  }
  std::vector<float> expected;
  nvfp4_moe_reference(reference, expected);
  const Nvfp4GpuInputs inputs{fixture.input, fixture.norm_weight, fixture.router_weight,
                            gate_scale, down_scale, fixture.gate_up, fixture.down};
  Nvfp4Gpu gpu({batch, shape.hidden, shape.intermediate, shape.experts, 1}, inputs,
               true, false, true, cache);
  const auto diagnostics = gpu.phase_diagnostics();
  gpu.dispatch(0);
  const auto actual = gpu.output();
  if (actual.size() != expected.size()) throw std::runtime_error("phased output size mismatch");
  const bool routes_match = std::ranges::equal(gpu.routed_experts(), fixture.routed_experts);
  float error = 0.0f, peak = 0.0f;
  double relative_l2 = 0.0;
  bool token_peaks_match = true;
  for (uint32_t token = 0; token < batch; ++token) {
    float token_peak = 0.0f;
    double squared_error = 0.0, norm = 0.0;
    for (size_t i = token * shape.hidden; i < (token + 1u) * shape.hidden; ++i) {
      if (!std::isfinite(actual[i]) || !std::isfinite(expected[i]))
        throw std::runtime_error("nonfinite phased output at index " + std::to_string(i));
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

bool xmx_phase_tests() {
  bool passed = check_phase_fixture(4, {64, 64, 8, 8}, 0, true);
  passed &= check_phase_fixture(1, {64, 128, 8, 8}, 0);
  passed &= check_phase_fixture(2, {128, 64, 13, 8}, 3);
  passed &= check_phase_fixture(3, {128, 192, 16, 8}, 3);
  passed &= check_phase_fixture(4, {128, 64, 32, 8}, 8);
  passed &= check_phase_fixture(4, {128, 192, 16, 8}, 2);  // U=14 with shared experts.
  // A second recording in the same submission must clear Down's atomic sums.
  passed &= check_phase_fixture(4, {128, 192, 16, 8}, 2, false, Nvfp4CacheMode::warm);
  // The fourth token selects experts 120–127 in the last Route workgroup.
  passed &= check_phase_fixture(4, {128, 64, 128, 8}, 40);
  // The full XMX tile covers shared experts and the last of 64 disjoint slots.
  // The two shapes also exercise both Down split-K panel counts.
  passed &= check_phase_fixture(6, {128, 128, 24, 8}, 2, false, Nvfp4CacheMode::warm);
  passed &= check_phase_fixture(8, {128, 64, 16, 8}, 1);
  passed &= check_phase_fixture(8, {128, 128, 64, 8}, 8);
  return passed;
}

PipelineSpec selected_spec() {
  if (std::getenv("ZERO_TRIAGE_SMALL")) return PipelineSpec{1,32,8,2};
  return PipelineSpec{};
}
struct Harness {
  VkDeviceContext ctx; ComputePipeline pipe; VkCommandPool pool{}; VkDescriptorPool dp{};
  Buffer input,norm,router,gate,up,down,routing; std::vector<Buffer> handoff,output,state; std::vector<VkDescriptorSet> sets;
  Harness(uint32_t n) : pipe(ctx,"build/moe_megakernel.spv",selected_spec()),
    input(ctx,selected_spec().batch_m*selected_spec().hidden*sizeof(float),VK_BUFFER_USAGE_STORAGE_BUFFER_BIT),
    norm(ctx,selected_spec().hidden*sizeof(float),VK_BUFFER_USAGE_STORAGE_BUFFER_BIT),
    router(ctx,selected_spec().experts*selected_spec().hidden*sizeof(float),VK_BUFFER_USAGE_STORAGE_BUFFER_BIT),
    gate(ctx,selected_spec().experts*selected_spec().intermediate*((selected_spec().hidden+255)/256)*144,VK_BUFFER_USAGE_STORAGE_BUFFER_BIT),
    up(ctx,selected_spec().experts*selected_spec().intermediate*((selected_spec().hidden+255)/256)*144,VK_BUFFER_USAGE_STORAGE_BUFFER_BIT),
    down(ctx,selected_spec().experts*selected_spec().hidden*((selected_spec().intermediate+255)/256)*144,VK_BUFFER_USAGE_STORAGE_BUFFER_BIT),
    routing(ctx,selected_spec().batch_m*16u*sizeof(uint32_t)+selected_spec().batch_m*selected_spec().hidden*sizeof(uint32_t),VK_BUFFER_USAGE_STORAGE_BUFFER_BIT) {
    std::fill(norm.data<float>(),norm.data<float>()+selected_spec().hidden,1.0f);
    if (!std::getenv("ZERO_TRIAGE_SMALL")) {
      auto f=make_fixture(4,2); f.norm.assign(2048,1.0f);
      std::memcpy(input.mapped(),f.input.data(),f.input.size()*sizeof(float));
      std::memcpy(router.mapped(),f.router.data(),f.router.size()*sizeof(float));
      std::memcpy(gate.mapped(),f.gate_q4k.data(),f.gate_q4k.size()*sizeof(float));
      std::memcpy(up.mapped(),f.up_q4k.data(),f.up_q4k.size()*sizeof(float));
      std::memcpy(down.mapped(),f.down_q4k.data(),f.down_q4k.size()*sizeof(float));
    }
    VkCommandPoolCreateInfo ci{VK_STRUCTURE_TYPE_COMMAND_POOL_CREATE_INFO}; ci.queueFamilyIndex=ctx.queue_family(); ci.flags=VK_COMMAND_POOL_CREATE_RESET_COMMAND_BUFFER_BIT; if(vkCreateCommandPool(ctx.device(),&ci,nullptr,&pool)!=VK_SUCCESS)throw std::runtime_error("command pool");
    VkDescriptorPoolSize ps{VK_DESCRIPTOR_TYPE_STORAGE_BUFFER,n*12}; VkDescriptorPoolCreateInfo di{VK_STRUCTURE_TYPE_DESCRIPTOR_POOL_CREATE_INFO};di.maxSets=n;di.poolSizeCount=1;di.pPoolSizes=&ps;if(vkCreateDescriptorPool(ctx.device(),&di,nullptr,&dp)!=VK_SUCCESS)throw std::runtime_error("descriptor pool");
    std::memset(routing.mapped(),0,routing.size()); if (std::getenv("ZERO_TRIAGE_SMALL")){std::memset(input.mapped(),0,input.size());std::memset(router.mapped(),0,router.size());std::memset(gate.mapped(),0,gate.size());std::memset(up.mapped(),0,up.size());std::memset(down.mapped(),0,down.size());}
    for(uint32_t i=0;i<n;++i){handoff.emplace_back(ctx,selected_spec().batch_m*8*selected_spec().intermediate*2,VK_BUFFER_USAGE_STORAGE_BUFFER_BIT);output.emplace_back(ctx,selected_spec().batch_m*selected_spec().hidden*sizeof(float),VK_BUFFER_USAGE_STORAGE_BUFFER_BIT);state.emplace_back(ctx,16,VK_BUFFER_USAGE_STORAGE_BUFFER_BIT|VK_BUFFER_USAGE_TRANSFER_DST_BIT);std::memset(handoff.back().mapped(),0,handoff.back().size());std::memset(output.back().mapped(),0,output.back().size());std::memset(state.back().mapped(),0,state.back().size());}
    std::vector<VkDescriptorSetLayout> ls(n,pipe.descriptor_set_layout());VkDescriptorSetAllocateInfo ai{VK_STRUCTURE_TYPE_DESCRIPTOR_SET_ALLOCATE_INFO};ai.descriptorPool=dp;ai.descriptorSetCount=n;ai.pSetLayouts=ls.data();sets.resize(n);if(vkAllocateDescriptorSets(ctx.device(),&ai,sets.data())!=VK_SUCCESS)throw std::runtime_error("descriptor sets");
    for(uint32_t i=0;i<n;++i){VkDescriptorBufferInfo b[10]={{input.handle(),0,input.size()},{norm.handle(),0,norm.size()},{router.handle(),0,router.size()},{gate.handle(),0,gate.size()},{up.handle(),0,up.size()},{down.handle(),0,down.size()},{handoff[i].handle(),0,handoff[i].size()},{output[i].handle(),0,output[i].size()},{state[i].handle(),0,state[i].size()},{routing.handle(),0,routing.size()}};VkWriteDescriptorSet w[10]{};for(uint32_t j=0;j<10;++j){w[j].sType=VK_STRUCTURE_TYPE_WRITE_DESCRIPTOR_SET;w[j].dstSet=sets[i];w[j].dstBinding=j;w[j].descriptorCount=1;w[j].descriptorType=VK_DESCRIPTOR_TYPE_STORAGE_BUFFER;w[j].pBufferInfo=&b[j];}vkUpdateDescriptorSets(ctx.device(),10,w,0,nullptr);}
  }
  ~Harness(){if(dp)vkDestroyDescriptorPool(ctx.device(),dp,nullptr);if(pool)vkDestroyCommandPool(ctx.device(),pool,nullptr);}
};
}

static int barrier_stress(uint32_t n){
  if (n >= 100 && !std::getenv("ZERO_TRIAGE_SMALL")) setenv("ZERO_TRIAGE_SMALL","1",1);
  const PipelineSpec spec=selected_spec(); Harness h(n); std::vector<VkCommandBuffer> cmds(n); VkCommandBufferAllocateInfo ai{VK_STRUCTURE_TYPE_COMMAND_BUFFER_ALLOCATE_INFO}; ai.commandPool=h.pool; ai.level=VK_COMMAND_BUFFER_LEVEL_PRIMARY; ai.commandBufferCount=n; if(vkAllocateCommandBuffers(h.ctx.device(),&ai,cmds.data())!=VK_SUCCESS) throw std::runtime_error("command buffers");
  for(uint32_t i=0;i<n;++i){
    *h.state[i].data<uint32_t>()=0; *reinterpret_cast<uint32_t*>(static_cast<char*>(h.state[i].mapped())+4)=0;
    VkCommandBufferBeginInfo bi{VK_STRUCTURE_TYPE_COMMAND_BUFFER_BEGIN_INFO}; if(vkBeginCommandBuffer(cmds[i],&bi)!=VK_SUCCESS) throw std::runtime_error("begin");
    vkCmdBindPipeline(cmds[i],VK_PIPELINE_BIND_POINT_COMPUTE,h.pipe.pipeline()); vkCmdBindDescriptorSets(cmds[i],VK_PIPELINE_BIND_POINT_COMPUTE,h.pipe.layout(),0,1,&h.sets[i],0,nullptr); h.pipe.dispatch(cmds[i],2); if(vkEndCommandBuffer(cmds[i])!=VK_SUCCESS) throw std::runtime_error("end");
    VkSubmitInfo submit{VK_STRUCTURE_TYPE_SUBMIT_INFO}; submit.commandBufferCount=1; submit.pCommandBuffers=&cmds[i]; if(vkQueueSubmit(h.ctx.queue(),1,&submit,VK_NULL_HANDLE)!=VK_SUCCESS) throw std::runtime_error("queue submit"); if ((i & 3u)==3u && vkQueueWaitIdle(h.ctx.queue())!=VK_SUCCESS) throw std::runtime_error("queue chunk idle");
  }
  if(vkDeviceWaitIdle(h.ctx.device())!=VK_SUCCESS) throw std::runtime_error("queue idle"); for(uint32_t i=0;i<n;++i)for(uint32_t j=0;j<h.output[i].size()/sizeof(float);++j)if(!std::isfinite(h.output[i].data<float>()[j]))throw std::runtime_error("non-finite output");
  if (!std::getenv("ZERO_TRIAGE_SMALL")) { auto f=make_fixture(4,2); std::vector<float> expected; moe_reference(f,expected); std::vector<float> actual(h.output[0].data<float>(),h.output[0].data<float>()+expected.size()); float err=max_abs_error(actual,expected); if(err>=1e-2f) throw std::runtime_error("GPU/CPU max_abs_err="+std::to_string(err)+" actual0="+std::to_string(actual[0])+" expected0="+std::to_string(expected[0])+" breadcrumb="+std::to_string(h.state[0].data<uint32_t>()[0])+" arrivals="+std::to_string(h.state[0].data<uint32_t>()[1])+" down_claimed="+std::to_string(h.state[0].data<uint32_t>()[3])+" route0="+std::to_string(h.routing.data<uint32_t>()[0])+" route_w0="+std::to_string(reinterpret_cast<float*>(h.routing.data<uint32_t>())[32])+" handoff0="+std::to_string(h.handoff[0].data<uint16_t>()[0])); std::cout<<"max_abs_err="<<err<<" U="<<distinct_experts(f)<<'\n'; }
  std::cout<<"PASS barrier_stress iterations="<<n<<" grid_workgroups=384+512\n"; return 0;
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

int main(int argc, char** argv) {
  const std::string gate = argc > 1 ? argv[1] : "all";
  try {
    if (gate == "dispatch_graph") return zero::run_dispatch_graph_tests() ? 0 : 1;
    if (gate == "profile_schedule") return zero::run_kernel_profile_tests() ? 0 : 1;
    if (gate == "fused_depth") return zero::run_fused_depth_tests() ? 0 : 1;
    if (gate == "fused_qkv") return zero::run_fused_qkv_tests() ? 0 : 1;
    if (gate == "fused_output") return zero::run_fused_output_tests() ? 0 : 1;
    if (gate == "fused_loop") return zero::run_fused_loop_tests() ? 0 : 1;
    if (gate == "fused_boundary") return zero::run_fused_boundary_tests() ? 0 : 1;
    if (gate == "fused_router") return zero::run_fused_router_tests() ? 0 : 1;
    if (gate == "fused_head") return zero::run_fused_head_tests() ? 0 : 1;
    if (gate == "fused_projections") return zero::run_attention_projection_tests() ? 0 : 1;
    if (gate == "loop_down_qkv") return zero::run_loop_down_tests() ? 0 : 1;
    if (gate == "fused_moe_down") return zero::run_fused_moe_down_tests() ? 0 : 1;
    if (gate == "embedding_norm") return zero::run_embedding_norm_tests() ? 0 : 1;
    if (gate == "fused_gqa_decode") return zero::run_fused_gqa_decode_tests() ? 0 : 1;
    if (gate == "boundary_route") return zero::run_boundary_route_tests() ? 0 : 1;
    if (gate == "boundary_loop") return zero::run_boundary_loop_tests() ? 0 : 1;
    if (gate == "depth_loop") return zero::run_depth_loop_tests() ? 0 : 1;
    if (gate == "tokenizer") {
      if (argc == 2) return zero::run_tokenizer_tests() ? 0 : 1;
      if (argc != 4 || std::string_view(argv[2]) != "--gguf")
        throw std::invalid_argument("usage: engine_tests tokenizer [--gguf FILE]");
      return zero::run_tokenizer_model_test(argv[3]) ? 0 : 1;
    }
    if (gate == "--xmx-phases") {
      if (argc == 2) return xmx_phase_tests() ? 0 : 1;
      if (argc != 4 || std::string(argv[2]) != "--gguf")
        throw std::invalid_argument("usage: engine_tests --xmx-phases [--gguf FILE]");
      const int first = zero::run_real_nvfp4(argv[3], 0, true, false, 0, true);
      const int second = zero::run_real_nvfp4(argv[3], 6, true, false, 0, true);
      return first || second;
    }
    if (gate == "--xmx") {
      if (argc == 2) return zero::nvfp4_xmx_megakernel_test() ? 0 : 1;
      if (argc != 4 || std::string(argv[2]) != "--gguf")
        throw std::invalid_argument("usage: engine_tests --xmx [--gguf FILE]");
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
    if (gate == "non_moe") return zero::run_non_moe_tests() ? 0 : 1;
    if (gate == "q4k_decode") return zero::q4k_codec_tests() ? 0 : 1;
    if (gate == "nvfp4_decode") return zero::nvfp4_codec_tests() && zero::nvfp4_gpu_tests() ? 0 : 1;
    if (gate == "xmx_nvfp4") return zero::xmx_nvfp4_tests() ? 0 : 1;
    if (gate == "xmx_int8") return zero::xmx_int8_tests() ? 0 : 1;
    if (gate == "nvfp4_reference") return zero::nvfp4_moe_reference_tests() ? 0 : 1;
    if (gate == "fixtures") return zero::run_moe_reference_tests() ? 0 : 1;
    if (gate == "gguf") return zero::run_gguf_tests() && zero::run_gguf_import_tests() ? 0 : 1;
    if (gate == "hardware") {
      zero::run_vk_device_tests();
      zero::run_vk_buffer_tests();
      std::cout << "PASS hardware\n";
      return 0;
    }
    if (gate == "barrier_stress") {
      uint32_t iterations = 10;
      if (argc >= 4 && std::string(argv[2]) == "--iterations") iterations = std::stoul(argv[3]);
      return barrier_stress(iterations);
    }
    if (gate != "all") throw std::invalid_argument("unknown test gate");
    return zero::q4k_codec_tests() && zero::nvfp4_codec_tests() && zero::nvfp4_gpu_tests() &&
           zero::xmx_nvfp4_tests() && zero::nvfp4_moe_reference_tests() &&
           zero::run_moe_reference_tests() && zero::run_gguf_tests() && zero::run_tokenizer_tests() &&
           zero::run_gguf_import_tests() && barrier_stress(1) == 0 ? 0 : 1;
  } catch (const std::exception& error) {
    std::cerr << "FAIL " << gate << ": " << error.what() << '\n';
    return 1;
  }
}

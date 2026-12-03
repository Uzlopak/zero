#include "test_support.hpp"
#include "vk_buffer.hpp"
#include "nvfp4_codec.hpp"
#include "vk_pipeline.hpp"

#include <cmath>
#include <algorithm>
#include <array>
#include <cstring>
#include <iostream>
#include <limits>

namespace zero {
namespace {

void run_tile(VkDeviceContext& ctx, const ComputePipeline& pipeline,
              const Buffer& a, const Buffer& b, const Buffer& c) {
  VkDescriptorPoolSize ps{VK_DESCRIPTOR_TYPE_STORAGE_BUFFER, 12};
  VkDescriptorPoolCreateInfo pi{VK_STRUCTURE_TYPE_DESCRIPTOR_POOL_CREATE_INFO};
  pi.maxSets = 1; pi.poolSizeCount = 1; pi.pPoolSizes = &ps;
  VkDescriptorPool pool{};
  if (vkCreateDescriptorPool(ctx.device(), &pi, nullptr, &pool) != VK_SUCCESS)
    test_require(false, "xmx descriptor pool");
  VkDescriptorSetLayout layout = pipeline.descriptor_set_layout();
  VkDescriptorSetAllocateInfo ai{VK_STRUCTURE_TYPE_DESCRIPTOR_SET_ALLOCATE_INFO};
  ai.descriptorPool = pool; ai.descriptorSetCount = 1; ai.pSetLayouts = &layout;
  VkDescriptorSet set{};
  if (vkAllocateDescriptorSets(ctx.device(), &ai, &set) != VK_SUCCESS)
    test_require(false, "xmx descriptor set");
  VkDescriptorBufferInfo bi[3] = {{a.handle(), 0, a.size()}, {b.handle(), 0, b.size()},
                                  {c.handle(), 0, c.size()}};
  VkWriteDescriptorSet writes[3]{};
  for (uint32_t i = 0; i < 3; ++i) {
    writes[i].sType = VK_STRUCTURE_TYPE_WRITE_DESCRIPTOR_SET; writes[i].dstSet = set;
    writes[i].dstBinding = i; writes[i].descriptorCount = 1;
    writes[i].descriptorType = VK_DESCRIPTOR_TYPE_STORAGE_BUFFER; writes[i].pBufferInfo = &bi[i];
  }
  vkUpdateDescriptorSets(ctx.device(), 3, writes, 0, nullptr);
  VkCommandPoolCreateInfo ci{VK_STRUCTURE_TYPE_COMMAND_POOL_CREATE_INFO};
  ci.queueFamilyIndex = ctx.queue_family(); VkCommandPool command_pool{};
  if (vkCreateCommandPool(ctx.device(), &ci, nullptr, &command_pool) != VK_SUCCESS)
    test_require(false, "xmx command pool");
  VkCommandBufferAllocateInfo cai{VK_STRUCTURE_TYPE_COMMAND_BUFFER_ALLOCATE_INFO};
  cai.commandPool = command_pool; cai.level = VK_COMMAND_BUFFER_LEVEL_PRIMARY; cai.commandBufferCount = 1;
  VkCommandBuffer command{};
  if (vkAllocateCommandBuffers(ctx.device(), &cai, &command) != VK_SUCCESS)
    test_require(false, "xmx command buffer");
  VkCommandBufferBeginInfo begin{VK_STRUCTURE_TYPE_COMMAND_BUFFER_BEGIN_INFO};
  if (vkBeginCommandBuffer(command, &begin) != VK_SUCCESS) test_require(false, "xmx begin");
  vkCmdBindDescriptorSets(command, VK_PIPELINE_BIND_POINT_COMPUTE, pipeline.layout(), 0, 1, &set, 0, nullptr);
  test_ok(pipeline.dispatch(command));
  VkMemoryBarrier barrier{VK_STRUCTURE_TYPE_MEMORY_BARRIER};
  barrier.srcAccessMask = VK_ACCESS_SHADER_WRITE_BIT;
  barrier.dstAccessMask = VK_ACCESS_HOST_READ_BIT;
  vkCmdPipelineBarrier(command, VK_PIPELINE_STAGE_COMPUTE_SHADER_BIT, VK_PIPELINE_STAGE_HOST_BIT,
                       0, 1, &barrier, 0, nullptr, 0, nullptr);
  if (vkEndCommandBuffer(command) != VK_SUCCESS) test_require(false, "xmx end");
  test_ok(ctx.submit_and_wait(command));
  vkDestroyCommandPool(ctx.device(), command_pool, nullptr);
  vkDestroyDescriptorPool(ctx.device(), pool, nullptr);
}
} // namespace

bool xmx_nvfp4_tests() {
  auto ctx = test_value(VkDeviceContext::create());
  auto pipeline = test_value(ComputePipeline::create(ctx, "build/xmx_nvfp4_test.spv", PipelineSpec{}));
  test_require(pipeline.subgroup_size()==8,"FP16 matrix tile must use SIMD8");
  constexpr auto storage = VK_BUFFER_USAGE_STORAGE_BUFFER_BIT;
  auto a = test_value(Buffer::create(ctx, 8u * 16u * sizeof(uint16_t), storage));
  auto b = test_value(Buffer::create(ctx, 16u * 8u * sizeof(uint16_t), storage));
  auto c = test_value(Buffer::create(ctx, 8u * 8u * sizeof(float), storage));
  std::fill_n(a.data<uint16_t>(), 8u * 16u, 0x3c00u);
  for (uint32_t k = 0; k < 16; ++k)
    for (uint32_t n = 0; n < 8; ++n)
      b.data<uint16_t>()[k * 8u + n] = (k == n) ? 0x3c00u : 0u;
  std::fill_n(c.data<float>(), 64u, std::numeric_limits<float>::quiet_NaN());
  run_tile(ctx, pipeline, a, b, c);
  float error = 0.0f;
  for (uint32_t i = 0; i < 64; ++i) {
    if (!std::isfinite(c.data<float>()[i])) return false;
    error = std::max(error, std::abs(c.data<float>()[i] - 1.0f));
  }
  std::cout << "xmx_nvfp4_tile max_abs_err=" << error
            << " actual0=" << c.data<float>()[0] << " actual1=" << c.data<float>()[1] << '\n';
  return error < 1e-3f;
}

bool xmx_int8_tests() {
  auto ctx = test_value(VkDeviceContext::create());
  if (!ctx.xmx_int8_supported() || !ctx.xmx_anv_accumulator_layout())
    test_require(false, "signed XMX 8x8x32 with the Arc 140T ANV fragment layout is unavailable");
  auto mapping_pipeline = test_value(ComputePipeline::create(ctx, "build/xmx_int8_simd8_map.spv", {4, 2048, 768, 128, 0, true}));
  test_require(mapping_pipeline.subgroup_size() == 8, "cooperative-matrix mapping probe must use SIMD8");
  constexpr auto storage = VK_BUFFER_USAGE_STORAGE_BUFFER_BIT;
  auto mapping_input = test_value(Buffer::create(ctx, (8u * 8u + 8u * 8u + 32u * 2u + 4u) * sizeof(uint32_t), storage));
  auto mapping_output = test_value(Buffer::create(ctx, (8u * 32u + 8u * 8u + 8u * 32u * 2u) * sizeof(uint32_t), storage));
  auto mapping_unused = test_value(Buffer::create(ctx, 4, storage));
  for (uint32_t row = 0; row < 8; ++row)
    for (uint32_t word = 0; word < 8; ++word) {
      uint32_t packed = 0;
      for (uint32_t byte = 0; byte < 4; ++byte)
        packed |= ((row * 32u + word * 4u + byte) & 255u) << (byte * 8u);
      mapping_input.data<uint32_t>()[row * 8u + word] = packed;
    }
  for (uint32_t row = 0; row < 8; ++row)
    for (uint32_t col = 0; col < 8; ++col)
      mapping_input.data<uint32_t>()[64u + row * 8u + col] = 1000u + row * 8u + col;
  for (uint32_t k = 0; k < 32; ++k)
    for (uint32_t word = 0; word < 2; ++word) {
      uint32_t packed = 0;
      for (uint32_t byte = 0; byte < 4; ++byte)
        packed |= ((k * 8u + word * 4u + byte) & 255u) << (byte * 8u);
      mapping_input.data<uint32_t>()[128u + k * 2u + word] = packed;
    }
  for (uint32_t word = 0; word < 4; ++word) {
    uint32_t packed = 0;
    // Raw GGUF K16 stores low K0..7 and high K8..15 nibble planes.
    for (uint32_t byte = 0; byte < 4; ++byte) {
      const uint32_t low=(word%2u)*4u+byte;
      packed|=(low|((low+8u)<<4u))<<(byte*8u);
    }
    mapping_input.data<uint32_t>()[192u + word] = packed;
  }
  std::fill_n(mapping_output.data<uint32_t>(), 8u * 104u, UINT32_MAX);
  run_tile(ctx, mapping_pipeline, mapping_input, mapping_unused, mapping_output);
  std::array<bool, 256> seen{};
  std::cout << "xmx_int8_simd8_A_map=";
  for (uint32_t lane = 0; lane < 8; ++lane) {
    if (lane) std::cout << ';';
    std::cout << lane << "->K" << lane * 4u << ".." << lane * 4u + 3u;
    for (uint32_t component = 0; component < 32; ++component) {
      const uint32_t value = mapping_output.data<uint32_t>()[lane * 32u + component];
      if (value >= seen.size() || seen[value] || value / 32u != component / 4u ||
          value % 32u != lane * 4u + component % 4u) return false;
      seen[value] = true;
    }
  }
  if (!std::all_of(seen.begin(), seen.end(), [](bool value) { return value; })) return false;
  std::cout << "\nxmx_int8_simd8_C_map=";
  std::array<bool, 64> seen_accumulator{};
  for (uint32_t lane = 0; lane < 8; ++lane) {
    if (lane) std::cout << ';';
    std::cout << lane << "->N" << lane;
    for (uint32_t component = 0; component < 8; ++component) {
      const uint32_t value = mapping_output.data<uint32_t>()[256u + lane * 8u + component];
      if (value < 1000u || value >= 1064u || seen_accumulator[value - 1000u] ||
          (value - 1000u) / 8u != component || (value - 1000u) % 8u != lane) return false;
      seen_accumulator[value - 1000u] = true;
    }
  }
  if (!std::all_of(seen_accumulator.begin(), seen_accumulator.end(), [](bool value) { return value; })) return false;
  std::cout << "\nxmx_int8_simd8_B_map=";
  std::array<bool, 256> seen_b{};
  for (uint32_t lane = 0; lane < 8; ++lane) {
    if (lane) std::cout << ';';
    std::cout << lane << "->N" << lane;
    for (uint32_t component = 0; component < 32; ++component) {
      const uint32_t value = mapping_output.data<uint32_t>()[320u + lane * 32u + component];
      if (value >= seen_b.size() || seen_b[value] || value / 8u != component || value % 8u != lane)
        return false;
      seen_b[value] = true;
    }
  }
  if (!std::all_of(seen_b.begin(), seen_b.end(), [](bool value) { return value; })) return false;
  constexpr std::array<int, 16> decoded_i8{0,1,2,3,4,6,8,12,0,-1,-2,-3,-4,-6,-8,-12};
  for (uint32_t lane = 0; lane < 8; ++lane)
    for (uint32_t component = 0; component < 32; ++component) {
      const uint32_t value = mapping_output.data<uint32_t>()[576u + lane * 32u + component];
      if (value != (static_cast<uint32_t>(decoded_i8[component % 16u]) & 255u)) return false;
    }
  std::cout << "xmx_int8_simd8_weight_decode=K0..31 PASS\n";
  return true;
}

}  // namespace zero

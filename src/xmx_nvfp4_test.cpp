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
  auto pipeline = test_value(ComputePipeline::create(ctx, "build/xmx_int8_test.spv", {4, 2048, 768, 128, 0, true}));
  constexpr auto storage = VK_BUFFER_USAGE_STORAGE_BUFFER_BIT;
  std::array<BlockNVFP4, 8> weights{};
  for (uint32_t col = 0; col < 8; ++col) {
    weights[col].scales[0] = uint8_t(124 + col % 3);
    weights[col].scales[1] = uint8_t(126 - col % 3);
    for (uint32_t i = 0; i < 32; ++i)
      weights[col].qs[i] = uint8_t((i * 37u + col * 53u + 0x19u) & 255u);
  }
  auto a = test_value(Buffer::create(ctx, 4u * 32u * sizeof(float), storage));
  auto b = test_value(Buffer::create(ctx, sizeof(weights), storage));
  auto c = test_value(Buffer::create(ctx, 4u * 8u * sizeof(float), storage));
  for (uint32_t t = 0; t < 4; ++t)
    for (uint32_t k = 0; k < 32; ++k)
      a.data<float>()[t * 32u + k] = (t == 3u && k >= 16u) ? 0.0f :
          (k < 16u ? 0.07f : 0.026f) * std::sin(float((t + 1u) * (k + 1u)) * 0.63f);
  std::memcpy(b.mapped(), weights.data(), sizeof(weights));
  std::fill_n(c.data<float>(), 32u, std::numeric_limits<float>::quiet_NaN());
  run_tile(ctx, pipeline, a, b, c);
  float fp_error = 0.0f, quant_error = 0.0f;
  for (uint32_t t = 0; t < 4; ++t) {
    float scales[2]{};
    for (uint32_t k = 0; k < 32; ++k)
      scales[k / 16u] = std::max(scales[k / 16u], std::abs(a.data<float>()[t * 32u + k]));
    for (auto& scale : scales) scale /= 127.0f;
    for (uint32_t col = 0; col < 8; ++col) {
      const auto decoded = nvfp4_decode_block(weights[col]);
      float expected = 0.0f, quantized = 0.0f;
      for (uint32_t k = 0; k < 32; ++k) {
        const float v = a.data<float>()[t * 32u + k], scale = scales[k / 16u];
        expected += v * decoded[k];
        if (scale > 0.0f) quantized += std::nearbyint(v / scale) * scale * decoded[k];
      }
      const float actual = c.data<float>()[t * 8u + col];
      if (!std::isfinite(actual)) return false;
      fp_error = std::max(fp_error, std::abs(actual - expected));
      quant_error = std::max(quant_error, std::abs(actual - quantized));
    }
  }
  std::cout << "xmx_int8_tile max_abs_err=" << fp_error
            << " quantized_reference_err=" << quant_error << '\n';
  return fp_error < 1e-2f && quant_error < 1e-6f;
}

}  // namespace zero

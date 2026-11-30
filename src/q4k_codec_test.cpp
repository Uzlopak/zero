#include "test_support.hpp"
#include "q4k_codec.hpp"
#include "vk_buffer.hpp"
#include "vk_pipeline.hpp"

#include <cmath>
#include <cstdint>
#include <cstring>
#include <iostream>
#include <vector>

namespace zero {
bool q4k_codec_tests() {
  BlockQ4K b{0x3c00, 0x3c00, {}, {}}; // d = dmin = 1
  const uint8_t pattern[12] = {0x45, 0x8a, 0xc3, 0x0f, 0x12, 0x23,
                               0x34, 0x3f, 0xa1, 0xb2, 0xc3, 0xd4};
  for (uint32_t i = 0; i < 12; ++i) b.scales[i] = pattern[i];
  for (uint32_t i = 0; i < 128; ++i) b.qs[i] = static_cast<uint8_t>(i ^ (i >> 1u));
  const auto decoded = decode_block(b);
  const uint8_t expected_scales[8] = {5, 10, 3, 15, 17, 34, 51, 4};
  const uint8_t expected_minima[8] = {18, 35, 52, 63, 10, 11, 12, 13};
  for (uint32_t i = 0; i < 256; ++i) {
    const auto item = decode_q4k(b, i);
    if (item.q > 15 || item.scale > 63 || item.min > 63 ||
        item.scale != expected_scales[i / 32u] || item.min != expected_minima[i / 32u] ||
        !std::isfinite(item.value) || item.value != decoded[i]) return false;
  }
  if (decode_q4k(b, 256).q != decode_q4k(b, 0).q) return false;

  // Exercise the zero-copy SSBO-indexed pair helper against two blocks.
  BlockQ4K second = b;
  second.d = 0x251eu;
  second.dmin = 0x211eu;
  std::vector<uint32_t> words(72);
  std::memcpy(words.data(), &b, sizeof b);
  std::memcpy(words.data() + 36, &second, sizeof second);
  auto ctx = test_value(VkDeviceContext::create());
  auto pipeline = test_value(ComputePipeline::create(ctx, "build/q4k_decode_test.spv", PipelineSpec{}));
  test_require(pipeline.subgroup_size()==8,"Q4_K decoder must use SIMD8");
  auto input = test_value(Buffer::create(ctx, words.size() * sizeof(uint32_t), VK_BUFFER_USAGE_STORAGE_BUFFER_BIT));
  auto output = test_value(Buffer::create(ctx, 512 * sizeof(float), VK_BUFFER_USAGE_STORAGE_BUFFER_BIT));
  std::memcpy(input.mapped(), words.data(), words.size() * sizeof(uint32_t));
  std::memset(output.mapped(), 0, output.size());
  VkDescriptorPoolSize pool_size{VK_DESCRIPTOR_TYPE_STORAGE_BUFFER, 12};
  VkDescriptorPoolCreateInfo pool_info{VK_STRUCTURE_TYPE_DESCRIPTOR_POOL_CREATE_INFO};
  pool_info.maxSets = 1; pool_info.poolSizeCount = 1; pool_info.pPoolSizes = &pool_size;
  VkDescriptorPool pool{};
  if (vkCreateDescriptorPool(ctx.device(), &pool_info, nullptr, &pool) != VK_SUCCESS)
    test_require(false, "q4k test descriptor pool");
  VkDescriptorSetLayout layout = pipeline.descriptor_set_layout();
  VkDescriptorSetAllocateInfo alloc{VK_STRUCTURE_TYPE_DESCRIPTOR_SET_ALLOCATE_INFO};
  alloc.descriptorPool = pool; alloc.descriptorSetCount = 1; alloc.pSetLayouts = &layout;
  VkDescriptorSet set{};
  if (vkAllocateDescriptorSets(ctx.device(), &alloc, &set) != VK_SUCCESS)
    test_require(false, "q4k test descriptor set");
  VkDescriptorBufferInfo infos[2] = {{input.handle(), 0, input.size()}, {output.handle(), 0, output.size()}};
  VkWriteDescriptorSet writes[2]{};
  for (uint32_t i = 0; i < 2; ++i) {
    writes[i].sType = VK_STRUCTURE_TYPE_WRITE_DESCRIPTOR_SET; writes[i].dstSet = set;
    writes[i].dstBinding = i; writes[i].descriptorCount = 1;
    writes[i].descriptorType = VK_DESCRIPTOR_TYPE_STORAGE_BUFFER; writes[i].pBufferInfo = &infos[i];
  }
  vkUpdateDescriptorSets(ctx.device(), 2, writes, 0, nullptr);
  VkCommandPoolCreateInfo command_pool_info{VK_STRUCTURE_TYPE_COMMAND_POOL_CREATE_INFO};
  command_pool_info.queueFamilyIndex = ctx.queue_family();
  VkCommandPool command_pool{};
  if (vkCreateCommandPool(ctx.device(), &command_pool_info, nullptr, &command_pool) != VK_SUCCESS)
    test_require(false, "q4k test command pool");
  VkCommandBufferAllocateInfo command_alloc{VK_STRUCTURE_TYPE_COMMAND_BUFFER_ALLOCATE_INFO};
  command_alloc.commandPool = command_pool; command_alloc.level = VK_COMMAND_BUFFER_LEVEL_PRIMARY;
  command_alloc.commandBufferCount = 1;
  VkCommandBuffer command{};
  if (vkAllocateCommandBuffers(ctx.device(), &command_alloc, &command) != VK_SUCCESS)
    test_require(false, "q4k test command buffer");
  VkCommandBufferBeginInfo begin{VK_STRUCTURE_TYPE_COMMAND_BUFFER_BEGIN_INFO};
  if (vkBeginCommandBuffer(command, &begin) != VK_SUCCESS) test_require(false, "q4k test begin");
  vkCmdBindDescriptorSets(command, VK_PIPELINE_BIND_POINT_COMPUTE, pipeline.layout(), 0, 1, &set, 0, nullptr);
  test_ok(pipeline.dispatch(command,2));
  if (vkEndCommandBuffer(command) != VK_SUCCESS) test_require(false, "q4k test end");
  test_ok(ctx.submit_and_wait(command));
  const auto expected0 = decode_block(b), expected1 = decode_block(second);
  float error = 0.0f;
  for (uint32_t i = 0; i < 256; ++i) {
    error = std::max(error, std::abs(output.data<float>()[i] - expected0[i]));
    error = std::max(error, std::abs(output.data<float>()[256 + i] - expected1[i]));
  }
  vkDestroyCommandPool(ctx.device(), command_pool, nullptr);
  vkDestroyDescriptorPool(ctx.device(), pool, nullptr);
  if (error >= 1e-5f) { uint32_t worst = 0; float worst_error = 0;
    for (uint32_t i = 0; i < 512; ++i) { float e = std::abs(output.data<float>()[i] - (i < 256 ? expected0[i] : expected1[i - 256])); if (e > worst_error) { worst_error = e; worst = i; } }
    std::cerr << "q4k GPU helper max_abs_err=" << error << " worst=" << worst
                               << " actual0=" << output.data<float>()[0]
                               << " expected0=" << expected0[0]
                               << " actual31=" << output.data<float>()[31]
                               << " expected31=" << expected0[31]
                               << " actual32=" << output.data<float>()[32]
                               << " expected32=" << expected0[32]
                               << " actual224=" << output.data<float>()[224]
                               << " expected224=" << expected0[224] << '\n'; }
  return error < 1e-5f;
}

bool run_q4k_codec_tests() { return q4k_codec_tests(); }
} // namespace zero

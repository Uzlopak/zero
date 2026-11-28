#include "vk_buffer.hpp"
#include "nvfp4_codec.hpp"
#include "vk_pipeline.hpp"

#include <cmath>
#include <algorithm>
#include <cstring>
#include <iostream>
#include <stdexcept>

namespace zero {

bool xmx_nvfp4_tests() {
  VkDeviceContext ctx;
  ComputePipeline pipeline(ctx, "build/xmx_nvfp4_test.spv", PipelineSpec{});
  Buffer a(ctx, 8u * 16u * sizeof(uint16_t), VK_BUFFER_USAGE_STORAGE_BUFFER_BIT);
  Buffer b(ctx, 16u * 8u * sizeof(uint16_t), VK_BUFFER_USAGE_STORAGE_BUFFER_BIT);
  Buffer c(ctx, 8u * 8u * sizeof(float), VK_BUFFER_USAGE_STORAGE_BUFFER_BIT);
  auto *ap = a.data<uint16_t>();
  auto *bp = b.data<uint16_t>();
  for (uint32_t i = 0; i < 8u * 16u; ++i) ap[i] = 0x3c00u;
  for (uint32_t k = 0; k < 16; ++k)
    for (uint32_t n = 0; n < 8; ++n)
      bp[k * 8u + n] = (k == n) ? 0x3c00u : 0u;
  std::memset(c.mapped(), 0, c.size());

  VkDescriptorPoolSize ps{VK_DESCRIPTOR_TYPE_STORAGE_BUFFER, 12};
  VkDescriptorPoolCreateInfo pi{VK_STRUCTURE_TYPE_DESCRIPTOR_POOL_CREATE_INFO};
  pi.maxSets = 1; pi.poolSizeCount = 1; pi.pPoolSizes = &ps;
  VkDescriptorPool pool{};
  if (vkCreateDescriptorPool(ctx.device(), &pi, nullptr, &pool) != VK_SUCCESS)
    throw std::runtime_error("xmx descriptor pool");
  VkDescriptorSetLayout layout = pipeline.descriptor_set_layout();
  VkDescriptorSetAllocateInfo ai{VK_STRUCTURE_TYPE_DESCRIPTOR_SET_ALLOCATE_INFO};
  ai.descriptorPool = pool; ai.descriptorSetCount = 1; ai.pSetLayouts = &layout;
  VkDescriptorSet set{};
  if (vkAllocateDescriptorSets(ctx.device(), &ai, &set) != VK_SUCCESS)
    throw std::runtime_error("xmx descriptor set");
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
    throw std::runtime_error("xmx command pool");
  VkCommandBufferAllocateInfo cai{VK_STRUCTURE_TYPE_COMMAND_BUFFER_ALLOCATE_INFO};
  cai.commandPool = command_pool; cai.level = VK_COMMAND_BUFFER_LEVEL_PRIMARY; cai.commandBufferCount = 1;
  VkCommandBuffer command{}; vkAllocateCommandBuffers(ctx.device(), &cai, &command);
  VkCommandBufferBeginInfo begin{VK_STRUCTURE_TYPE_COMMAND_BUFFER_BEGIN_INFO};
  if (vkBeginCommandBuffer(command, &begin) != VK_SUCCESS) throw std::runtime_error("xmx begin");
  vkCmdBindDescriptorSets(command, VK_PIPELINE_BIND_POINT_COMPUTE, pipeline.layout(), 0, 1, &set, 0, nullptr);
  pipeline.dispatch(command);
  if (vkEndCommandBuffer(command) != VK_SUCCESS) throw std::runtime_error("xmx end");
  ctx.submit_and_wait(command);
  float error = 0.0f;
  for (uint32_t i = 0; i < 64; ++i) error = std::max(error, std::abs(c.data<float>()[i] - 1.0f));
  std::cout << "xmx_nvfp4_tile max_abs_err=" << error
            << " actual0=" << c.data<float>()[0] << " actual1=" << c.data<float>()[1] << '\n';
  vkDestroyCommandPool(ctx.device(), command_pool, nullptr);
  vkDestroyDescriptorPool(ctx.device(), pool, nullptr);
  return error < 1e-3f;
}

}  // namespace zero

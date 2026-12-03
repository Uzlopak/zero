#include "test_support.hpp"
#include "nvfp4_codec.hpp"
#include "non_moe_gpu.hpp"
#include "vk_buffer.hpp"
#include "vk_pipeline.hpp"

#include <algorithm>
#include <bit>
#include <cmath>
#include <cstring>
#include <iostream>

namespace zero {

static void check_packed_gemv_values(VkDeviceContext& ctx) {
  constexpr std::array magnitude{0.f, 1.f, 2.f, 3.f, 4.f, 6.f, 8.f, 12.f};
  std::array<uint32_t, 256> words;
  for (uint32_t i = 0; i < words.size(); ++i)
    words[i] = 0x96a053c0u | (i & 15u) | ((i >> 4) << 16);
  auto input = test_value(kernel_upload<uint32_t>(ctx, words));
  auto output = test_value(kernel_buffer(ctx, words.size() * 3 * sizeof(float)));
  auto batch = test_value(KernelBatch::create(ctx));
  test_ok(batch.add("packed E2M1 and UE4M3", "packed_nvfp4_test", {}, {32,1,1},
      {{0,input}, {1,output,true}}));
  test_ok(batch.run());
  for (uint32_t i = 0; i < words.size(); ++i) {
    for (uint32_t chain = 0; chain < 2; ++chain) {
      const auto nibble = (words[i] >> (16 * chain)) & 15u;
      const float expected = nibble < 8 ? magnitude[nibble] : -magnitude[nibble-8];
      test_require(output.data<uint32_t>()[3*i+chain] == std::bit_cast<uint32_t>(expected),
          "packed FP4 decode changed magnitude or sign");
    }
    const int exponent = (i >> 3) & 15u;
    const float mantissa = float(i & 7u) / 8.f;
    const float expected = i == 127 ? 0.f : exponent == 0 ? std::ldexp(mantissa,-7)
                                                           : std::ldexp(1.f+mantissa,exponent-8);
    test_require(output.data<float>()[3*i+2] == expected, "packed UE4M3 half-scale changed");
  }
}

bool nvfp4_gpu_tests() {
  BlockNVFP4 block{{0x7e,0x08,0x38,0x01}, {}};
  for (uint32_t i = 0; i < 32; ++i)
    block.qs[i] = static_cast<uint8_t>((i * 37u + 0x10u) & 255u);
  uint32_t words[9]{};
  std::memcpy(words, &block, sizeof(block));

  auto ctx = test_value(VkDeviceContext::create());
  check_packed_gemv_values(ctx);
  {
    std::array<uint32_t,256*9> blocks{};
    for(uint32_t encoded=0;encoded<256;++encoded) {
      blocks[encoded*9]=encoded*0x01010101u;
      std::fill_n(blocks.begin()+encoded*9+1,8,0x22222222u);
    }
    auto encoded=test_value(kernel_upload<uint32_t>(ctx,blocks));
    auto decoded=test_value(kernel_buffer(ctx,(256*64+16)*sizeof(float)));
    std::fill_n(decoded.data<float>(),256*64+16,-713.25f);
    auto batch=test_value(KernelBatch::create(ctx));
    test_ok(batch.add("all raw NVFP4 scale codes","nvfp4_decode_test",{}, {256,1,1},
        {{0,encoded},{1,decoded,true}}));
    test_ok(batch.run());
    for(uint32_t code=0;code<256;++code) {
      const uint32_t exponent=(code>>3)&15,mantissa=code&7;
      const float expected=code==127?0.0f:exponent==0?std::ldexp(float(mantissa),-9):
          std::ldexp(1.0f+float(mantissa)/8.0f,int(exponent)-7);
      for(uint32_t k=0;k<64;++k)
        test_require(decoded.data<float>()[code*64+k]==expected,"raw GPU UE4M3 256-code mismatch");
    }
    for(uint32_t k=256*64;k<256*64+16;++k)
      test_require(decoded.data<float>()[k]==-713.25f,"raw NVFP4 decoder wrote output guard");
  }
  auto pipeline = test_value(ComputePipeline::create(ctx, "build/nvfp4_decode_test.spv", PipelineSpec{}));
  test_require(pipeline.subgroup_size()==8,"NVFP4 decoder must use SIMD8");
  auto input = test_value(Buffer::create(ctx, sizeof(words), VK_BUFFER_USAGE_STORAGE_BUFFER_BIT));
  auto output = test_value(Buffer::create(ctx, 64 * sizeof(float), VK_BUFFER_USAGE_STORAGE_BUFFER_BIT));
  std::memcpy(input.mapped(), words, sizeof(words));
  std::memset(output.mapped(), 0, output.size());

  VkDescriptorPoolSize pool_size{VK_DESCRIPTOR_TYPE_STORAGE_BUFFER, 12};
  VkDescriptorPoolCreateInfo pool_info{VK_STRUCTURE_TYPE_DESCRIPTOR_POOL_CREATE_INFO};
  pool_info.maxSets = 1; pool_info.poolSizeCount = 1; pool_info.pPoolSizes = &pool_size;
  VkDescriptorPool pool{};
  if (vkCreateDescriptorPool(ctx.device(), &pool_info, nullptr, &pool) != VK_SUCCESS)
    test_require(false, "nvfp4 pool");
  VkDescriptorSetLayout layout = pipeline.descriptor_set_layout();
  VkDescriptorSetAllocateInfo allocate{VK_STRUCTURE_TYPE_DESCRIPTOR_SET_ALLOCATE_INFO};
  allocate.descriptorPool = pool; allocate.descriptorSetCount = 1; allocate.pSetLayouts = &layout;
  VkDescriptorSet set{};
  if (vkAllocateDescriptorSets(ctx.device(), &allocate, &set) != VK_SUCCESS)
    test_require(false, "nvfp4 set");
  VkDescriptorBufferInfo infos[2] = {{input.handle(), 0, input.size()}, {output.handle(), 0, output.size()}};
  VkWriteDescriptorSet writes[2]{};
  for (uint32_t i = 0; i < 2; ++i) {
    writes[i].sType = VK_STRUCTURE_TYPE_WRITE_DESCRIPTOR_SET; writes[i].dstSet = set;
    writes[i].dstBinding = i; writes[i].descriptorCount = 1;
    writes[i].descriptorType = VK_DESCRIPTOR_TYPE_STORAGE_BUFFER; writes[i].pBufferInfo = &infos[i];
  }
  vkUpdateDescriptorSets(ctx.device(), 2, writes, 0, nullptr);

  VkCommandPoolCreateInfo pool_create{VK_STRUCTURE_TYPE_COMMAND_POOL_CREATE_INFO};
  pool_create.queueFamilyIndex = ctx.queue_family(); VkCommandPool command_pool{};
  if (vkCreateCommandPool(ctx.device(), &pool_create, nullptr, &command_pool) != VK_SUCCESS)
    test_require(false, "nvfp4 command pool");
  VkCommandBufferAllocateInfo command_allocate{VK_STRUCTURE_TYPE_COMMAND_BUFFER_ALLOCATE_INFO};
  command_allocate.commandPool = command_pool; command_allocate.level = VK_COMMAND_BUFFER_LEVEL_PRIMARY;
  command_allocate.commandBufferCount = 1; VkCommandBuffer command{};
  if (vkAllocateCommandBuffers(ctx.device(), &command_allocate, &command) != VK_SUCCESS)
    test_require(false, "nvfp4 command buffer");
  VkCommandBufferBeginInfo begin{VK_STRUCTURE_TYPE_COMMAND_BUFFER_BEGIN_INFO};
  if (vkBeginCommandBuffer(command, &begin) != VK_SUCCESS) test_require(false, "nvfp4 begin");
  vkCmdBindDescriptorSets(command, VK_PIPELINE_BIND_POINT_COMPUTE, pipeline.layout(), 0, 1, &set, 0, nullptr);
  test_ok(pipeline.dispatch(command));
  if (vkEndCommandBuffer(command) != VK_SUCCESS) test_require(false, "nvfp4 end");
  test_ok(ctx.submit_and_wait(command));

  const auto expected = nvfp4_decode_block(block);
  float error = 0.0f; uint32_t worst = 0;
  for (uint32_t i = 0; i < 64; ++i) {
    const float current = std::abs(output.data<float>()[i] - expected[i]);
    if (current > error) { error = current; worst = i; }
  }
  if (error >= 1e-5f)
    std::cerr << "nvfp4 GPU max_abs_err=" << error << " worst=" << worst
              << " actual=" << output.data<float>()[worst] << " expected=" << expected[worst]
              << " actual0=" << output.data<float>()[0] << " actual1=" << output.data<float>()[1] << '\n';
  vkDestroyCommandPool(ctx.device(), command_pool, nullptr);
  vkDestroyDescriptorPool(ctx.device(), pool, nullptr);
  return error < 1e-5f;
}

}  // namespace zero

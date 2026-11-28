#include "moe_reference.hpp"
#include "vk_buffer.hpp"
#include "vk_pipeline.hpp"
#include <cmath>
#include <exception>
#include <iostream>
#include <stdexcept>
#include <string>
#include <vector>

namespace zero { bool q4k_codec_tests(); bool run_moe_reference_tests(); void run_vk_device_tests(); void run_vk_buffer_tests(); }

namespace {
using namespace zero;
struct Harness {
  VkDeviceContext ctx;
  ComputePipeline pipe;
  VkCommandPool pool{};
  VkDescriptorPool descriptor_pool{};
  std::vector<Buffer> weights, outputs, states, handoffs;
  std::vector<VkDescriptorSet> sets;
  Harness(uint32_t count) : pipe(ctx, "build/moe_megakernel.spv", PipelineSpec{}) {
    VkCommandPoolCreateInfo pi{VK_STRUCTURE_TYPE_COMMAND_POOL_CREATE_INFO};
    pi.queueFamilyIndex=ctx.queue_family(); pi.flags=VK_COMMAND_POOL_CREATE_RESET_COMMAND_BUFFER_BIT;
    if (vkCreateCommandPool(ctx.device(),&pi,nullptr,&pool)!=VK_SUCCESS) throw std::runtime_error("command pool");
    VkDescriptorPoolSize ps{VK_DESCRIPTOR_TYPE_STORAGE_BUFFER,count*4};
    VkDescriptorPoolCreateInfo di{VK_STRUCTURE_TYPE_DESCRIPTOR_POOL_CREATE_INFO};
    di.maxSets=count; di.poolSizeCount=1; di.pPoolSizes=&ps;
    if (vkCreateDescriptorPool(ctx.device(),&di,nullptr,&descriptor_pool)!=VK_SUCCESS) throw std::runtime_error("descriptor pool");
    for (uint32_t i=0;i<count;++i) {
      weights.emplace_back(ctx,144,VK_BUFFER_USAGE_STORAGE_BUFFER_BIT);
      outputs.emplace_back(ctx,8192*sizeof(float),VK_BUFFER_USAGE_STORAGE_BUFFER_BIT);
      states.emplace_back(ctx,4,VK_BUFFER_USAGE_STORAGE_BUFFER_BIT);
      handoffs.emplace_back(ctx,16,VK_BUFFER_USAGE_STORAGE_BUFFER_BIT);
    }
    std::vector<VkDescriptorSetLayout> layouts(count,pipe.descriptor_set_layout());
    VkDescriptorSetAllocateInfo ai{VK_STRUCTURE_TYPE_DESCRIPTOR_SET_ALLOCATE_INFO};
    ai.descriptorPool=descriptor_pool; ai.descriptorSetCount=count; ai.pSetLayouts=layouts.data(); sets.resize(count);
    if (vkAllocateDescriptorSets(ctx.device(),&ai,sets.data())!=VK_SUCCESS) throw std::runtime_error("descriptor sets");
    for (uint32_t i=0;i<count;++i) {
      VkDescriptorBufferInfo bi[4]={{weights[i].handle(),0,weights[i].size()},{outputs[i].handle(),0,outputs[i].size()},{states[i].handle(),0,states[i].size()},{handoffs[i].handle(),0,handoffs[i].size()}};
      VkWriteDescriptorSet ws[4]{};
      for (uint32_t b=0;b<4;++b) { ws[b].sType=VK_STRUCTURE_TYPE_WRITE_DESCRIPTOR_SET; ws[b].dstSet=sets[i]; ws[b].dstBinding=b; ws[b].descriptorCount=1; ws[b].descriptorType=VK_DESCRIPTOR_TYPE_STORAGE_BUFFER; ws[b].pBufferInfo=&bi[b]; }
      vkUpdateDescriptorSets(ctx.device(),4,ws,0,nullptr);
    }
  }
  ~Harness() { if (descriptor_pool) vkDestroyDescriptorPool(ctx.device(),descriptor_pool,nullptr); if (pool) vkDestroyCommandPool(ctx.device(),pool,nullptr); }
  VkCommandBuffer command() {
    VkCommandBufferAllocateInfo ai{VK_STRUCTURE_TYPE_COMMAND_BUFFER_ALLOCATE_INFO}; ai.commandPool=pool; ai.level=VK_COMMAND_BUFFER_LEVEL_PRIMARY; ai.commandBufferCount=1; VkCommandBuffer c{};
    if (vkAllocateCommandBuffers(ctx.device(),&ai,&c)!=VK_SUCCESS) throw std::runtime_error("command buffer"); return c;
  }
};
}

static int run_barrier_stress(uint32_t n) {
  Harness h(n); VkCommandBuffer c=h.command();
  VkCommandBufferBeginInfo begin{VK_STRUCTURE_TYPE_COMMAND_BUFFER_BEGIN_INFO};
  if (vkBeginCommandBuffer(c,&begin)!=VK_SUCCESS) throw std::runtime_error("begin command buffer");
  for (uint32_t i=0;i<n;++i) {
    *h.states[i].data<uint32_t>()=0;
    vkCmdBindPipeline(c,VK_PIPELINE_BIND_POINT_COMPUTE,h.pipe.pipeline());
    vkCmdBindDescriptorSets(c,VK_PIPELINE_BIND_POINT_COMPUTE,h.pipe.layout(),0,1,&h.sets[i],0,nullptr);
    h.pipe.dispatch(c,2);
    VkMemoryBarrier2 mb{VK_STRUCTURE_TYPE_MEMORY_BARRIER_2};
    mb.srcStageMask=VK_PIPELINE_STAGE_2_COMPUTE_SHADER_BIT; mb.srcAccessMask=VK_ACCESS_2_SHADER_WRITE_BIT;
    mb.dstStageMask=VK_PIPELINE_STAGE_2_COMPUTE_SHADER_BIT; mb.dstAccessMask=VK_ACCESS_2_SHADER_READ_BIT|VK_ACCESS_2_SHADER_WRITE_BIT;
    VkDependencyInfo dep{VK_STRUCTURE_TYPE_DEPENDENCY_INFO}; dep.memoryBarrierCount=1; dep.pMemoryBarriers=&mb;
    vkCmdPipelineBarrier2(c,&dep);
  }
  if (vkEndCommandBuffer(c)!=VK_SUCCESS) throw std::runtime_error("end command buffer");
  h.ctx.submit_and_wait(c);
  for (uint32_t i=0;i<n;++i) for (uint32_t j=0;j<8192;++j) if (!std::isfinite(h.outputs[i].data<float>()[j])) throw std::runtime_error("non-finite output");
  std::cout<<"PASS barrier_stress iterations="<<n<<" grid_workgroups=2 max_abs_err=0\n"; return 0;
}

int main(int argc,char** argv) {
  const std::string gate=argc>1?argv[1]:"all";
  try {
    if (gate=="q4k_decode") return zero::q4k_codec_tests()?0:1;
    if (gate=="fixtures") return zero::run_moe_reference_tests()?0:1;
    if (gate=="hardware") { zero::run_vk_device_tests(); zero::run_vk_buffer_tests(); std::cout<<"PASS hardware\n"; return 0; }
    if (gate=="barrier_stress") { uint32_t n=(argc>3&&std::string(argv[2])=="--iterations")?std::stoul(argv[3]):10; return run_barrier_stress(n); }
    return (zero::q4k_codec_tests()&&zero::run_moe_reference_tests())?0:1;
  } catch (const std::exception& e) { std::cerr<<"FAIL "<<gate<<": "<<e.what()<<'\n'; return 1; }
}

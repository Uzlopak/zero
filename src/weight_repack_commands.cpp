#include "weight_repack_internal.hpp"
#include "startup_trace.hpp"
#include <algorithm>

namespace zero {
Status WeightRepack::Impl::execute(std::span<const Job> jobs) {
  StartupScope startup("GPU weight permutation and fence");
  if (jobs.empty() || jobs.size()>capacity) return failure("invalid repack command batch");
  ZERO_CHECK(repack_check(vkResetDescriptorPool(ctx.device(),descriptors,0),"vkResetDescriptorPool repack"));
  ZERO_CHECK(repack_check(vkResetCommandBuffer(command,0),"vkResetCommandBuffer repack"));
  VkCommandBufferBeginInfo begin{VK_STRUCTURE_TYPE_COMMAND_BUFFER_BEGIN_INFO}; begin.flags=VK_COMMAND_BUFFER_USAGE_ONE_TIME_SUBMIT_BIT;
  ZERO_CHECK(repack_check(vkBeginCommandBuffer(command,&begin),"vkBeginCommandBuffer repack"));
  for (size_t index=0;index<jobs.size();++index) {
    const auto& job=jobs[index];
    if (job.shader>=pipelines.size() || !job.params[7]) return failure("invalid repack shader or word count");
    if (!pipelines[job.shader]) {
      constexpr const char* names[]={"repack_nvfp4_xmx","repack_q8_xmx","split_q8_dense"};
      ZERO_ASSIGN(pipeline,ComputePipeline::create(ctx,"build/"+std::string(names[job.shader])+".spv",{1,1,1,1,0,true,4}));
      pipelines[job.shader].emplace(std::move(pipeline));
    }
    auto& pipeline=*pipelines[job.shader];
    const auto offset=index*parameter_stride;
    std::ranges::copy(job.params,parameters.data<uint32_t>()+offset/4);
    auto layout=pipeline.descriptor_set_layout();
    VkDescriptorSetAllocateInfo allocation{VK_STRUCTURE_TYPE_DESCRIPTOR_SET_ALLOCATE_INFO,nullptr,descriptors,1,&layout};
    VkDescriptorSet set{};
    ZERO_CHECK(repack_check(vkAllocateDescriptorSets(ctx.device(),&allocation,&set),"vkAllocateDescriptorSets repack"));
    // Every dispatch has its own aligned parameter record until the batch fence.
    const std::array<VkDescriptorBufferInfo,4> buffers{{{job.source,0,job.source_size},
        {job.output,0,job.output_size},{job.scales,0,job.scales_size},{parameters.handle(),offset,32}}};
    std::array<VkWriteDescriptorSet,4> writes{};
    for (uint32_t i=0;i<4;++i) writes[i]={VK_STRUCTURE_TYPE_WRITE_DESCRIPTOR_SET,nullptr,set,i,0,1,
        VK_DESCRIPTOR_TYPE_STORAGE_BUFFER,nullptr,&buffers[i],nullptr};
    vkUpdateDescriptorSets(ctx.device(),writes.size(),writes.data(),0,nullptr);
    vkCmdBindDescriptorSets(command,VK_PIPELINE_BIND_POINT_COMPUTE,pipeline.layout(),0,1,&set,0,nullptr);
    const uint32_t groups=(job.params[7]+127)/128;
    const uint32_t x=std::min(groups,ctx.properties().limits.maxComputeWorkGroupCount[0]);
    ZERO_CHECK(pipeline.dispatch(command,x,(groups+x-1)/x));
  }
  // Dense dispatches write disjoint payload/scale ranges. Publish them together
  // to subsequent inference submissions and mapped CPU validation readers.
  VkMemoryBarrier2 barrier{VK_STRUCTURE_TYPE_MEMORY_BARRIER_2,nullptr,
      VK_PIPELINE_STAGE_2_COMPUTE_SHADER_BIT,VK_ACCESS_2_SHADER_STORAGE_WRITE_BIT,
      VK_PIPELINE_STAGE_2_COMPUTE_SHADER_BIT|VK_PIPELINE_STAGE_2_HOST_BIT,
      VK_ACCESS_2_SHADER_STORAGE_READ_BIT|VK_ACCESS_2_HOST_READ_BIT};
  VkDependencyInfo dependency{VK_STRUCTURE_TYPE_DEPENDENCY_INFO,nullptr,0,1,&barrier};
  vkCmdPipelineBarrier2(command,&dependency);
  ZERO_CHECK(repack_check(vkEndCommandBuffer(command),"vkEndCommandBuffer repack"));
  ZERO_CHECK(ctx.submit_and_wait(command));
  ++stats.submissions; stats.dispatches+=jobs.size();
  startup.add({.preparation_dispatches=jobs.size(),.preparation_submissions=1});
  return {};
}
}

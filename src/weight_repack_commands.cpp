#include "weight_repack_internal.hpp"
#include "startup_trace.hpp"
#include <algorithm>

namespace zero {
Status WeightRepack::Impl::execute(std::span<const Job> jobs,size_t slot_index) {
  StartupScope startup("Submit GPU weight permutation batch");
  if (jobs.empty() || jobs.size()>capacity) return failure("invalid repack command batch");
  auto& slot=slots[slot_index];
  const auto command=slot.command;
  const auto descriptors=slot.descriptors;
  auto& parameters=slot.parameters;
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
    // Every dispatch owns its aligned parameter record until this slot retires.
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
  if (timeline) {
    const uint64_t value=serial+1;
    VkTimelineSemaphoreSubmitInfo timeline_info{VK_STRUCTURE_TYPE_TIMELINE_SEMAPHORE_SUBMIT_INFO};
    timeline_info.signalSemaphoreValueCount=1; timeline_info.pSignalSemaphoreValues=&value;
    VkSubmitInfo submit{VK_STRUCTURE_TYPE_SUBMIT_INFO,&timeline_info};
    submit.commandBufferCount=1; submit.pCommandBuffers=&command;
    submit.signalSemaphoreCount=1; submit.pSignalSemaphores=&timeline;
    ZERO_CHECK(repack_check(vkQueueSubmit(ctx.queue(),1,&submit,VK_NULL_HANDLE),"vkQueueSubmit repack"));
    slot.completion=value; serial=value;
    const auto active=std::ranges::count_if(slots,[](const Slot& s){return s.completion!=0;});
    stats.max_in_flight=std::max(stats.max_in_flight,uint64_t(active));
  } else {
    ZERO_CHECK(ctx.submit_and_wait(command)); ++stats.waits;
  }
  ++stats.submissions; stats.dispatches+=jobs.size();
  startup.add({.preparation_dispatches=jobs.size(),.preparation_submissions=1});
  return {};
}
Status WeightRepack::Impl::wait_slot(size_t index) {
  const auto value=slots[index].completion;
  if (!value) return {};
  StartupScope wait("Wait for weight staging slot reuse");
  VkSemaphoreWaitInfo info{VK_STRUCTURE_TYPE_SEMAPHORE_WAIT_INFO};
  info.semaphoreCount=1; info.pSemaphores=&timeline; info.pValues=&value;
  ++stats.waits;
  const auto result=vkWaitSemaphores(ctx.device(),&info,UINT64_MAX);
  if (result!=VK_SUCCESS) {
    auto status=repack_check(result,"vkWaitSemaphores repack");
    if (result!=VK_ERROR_DEVICE_LOST) {
      const auto cleanup=vkQueueWaitIdle(ctx.queue());
      if (cleanup!=VK_SUCCESS) status.error().message+="; cleanup vkQueueWaitIdle returned "+std::to_string(cleanup);
    }
    for (auto& slot:slots) slot.completion=0;
    return status;
  }
  for (auto& slot:slots) if (slot.completion<=value) slot.completion=0;
  return {};
}
Status WeightRepack::Impl::drain() {
  const auto last=slots[1].completion>slots[0].completion?1u:0u;
  return wait_slot(last);
}
}

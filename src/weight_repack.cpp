#include "weight_repack_internal.hpp"
#include "startup_trace.hpp"
#include "gguf.hpp"
#include <algorithm>
#include <cstdlib>
#include <iostream>

namespace zero {
WeightRepack::WeightRepack(std::unique_ptr<Impl> impl):impl_(std::move(impl)) {}
WeightRepack::~WeightRepack()=default;
Result<std::unique_ptr<WeightRepack>> WeightRepack::create(VkDeviceContext& ctx,const GgufFile& file,
    WeightRepackOptions options) {
  options.writable_source=false;
  if (const auto* setting=std::getenv("ZERO_GGUF_COPY_THREADS")) {
    ZERO_ASSIGN(workers,parse_number<uint32_t>(setting,"ZERO_GGUF_COPY_THREADS"));
    if (workers<4 || workers>8) return failure("ZERO_GGUF_COPY_THREADS must be four to eight");
    options.copy_workers=workers;
  }
  if (const auto* setting=std::getenv("ZERO_GGUF_RECLAIM_GIB")) {
    ZERO_ASSIGN(gib,parse_number<uint64_t>(setting,"ZERO_GGUF_RECLAIM_GIB"));
    if (gib>(UINT64_MAX>>30)) return failure("ZERO_GGUF_RECLAIM_GIB is too large");
    options.reclaim_below=gib<<30;
  }
  ZERO_ASSIGN(repack,create(ctx,file.data(),file.mapped_length(),options));
  repack->impl_->file=&file;
  return repack;
}
Result<std::unique_ptr<WeightRepack>> WeightRepack::create(VkDeviceContext& ctx,
    const uint8_t* mapping,size_t length,WeightRepackOptions options) {
  const auto staging_bytes=options.staging_bytes;
  if (!ctx.device() || !mapping || !length || staging_bytes<256 ||
      staging_bytes%4 || staging_bytes>ctx.properties().limits.maxStorageBufferRange ||
      !options.copy_workers || options.copy_workers>8)
    return failure("invalid weight repack source or staging capacity");
  auto impl=std::make_unique<Impl>(ctx,mapping,length,options);
  ZERO_CHECK(impl->initialize());
  return std::unique_ptr<WeightRepack>(new WeightRepack(std::move(impl)));
}
WeightRepack::Impl::~Impl() {
  if (!reading_source.empty()) {
    const auto loaded=read->wait();
    if (!loaded) std::cerr<<"weight read cleanup: "<<loaded.error().message<<'\n';
  }
  const auto status=drain();
  if (!status) std::cerr<<"weight repack cleanup: "<<status.error().message<<'\n';
  if (pool) vkDestroyCommandPool(ctx.device(),pool,nullptr);
  for (auto& slot:slots) if (slot.descriptors) vkDestroyDescriptorPool(ctx.device(),slot.descriptors,nullptr);
  if (timeline) vkDestroySemaphore(ctx.device(),timeline,nullptr);
}
Status WeightRepack::Impl::initialize() {
  VkPhysicalDeviceExternalMemoryHostPropertiesEXT host{VK_STRUCTURE_TYPE_PHYSICAL_DEVICE_EXTERNAL_MEMORY_HOST_PROPERTIES_EXT};
  VkPhysicalDeviceProperties2 properties{VK_STRUCTURE_TYPE_PHYSICAL_DEVICE_PROPERTIES_2,&host};
  if (ctx.external_memory_host()) {
    vkGetPhysicalDeviceProperties2(ctx.physical_device(),&properties);
    alignment=host.minImportedHostPointerAlignment;
  }
  const auto parameter_alignment=std::max<VkDeviceSize>(32,ctx.properties().limits.minStorageBufferOffsetAlignment);
  if (parameter_alignment>SIZE_MAX/capacity) return failure("repack parameter alignment exceeds host range");
  parameter_stride=size_t(parameter_alignment);
  VkCommandPoolCreateInfo info{VK_STRUCTURE_TYPE_COMMAND_POOL_CREATE_INFO};
  info.flags=VK_COMMAND_POOL_CREATE_RESET_COMMAND_BUFFER_BIT; info.queueFamilyIndex=ctx.queue_family();
  ZERO_CHECK(repack_check(vkCreateCommandPool(ctx.device(),&info,nullptr,&pool),"vkCreateCommandPool repack"));
  VkCommandBufferAllocateInfo allocation{VK_STRUCTURE_TYPE_COMMAND_BUFFER_ALLOCATE_INFO};
  allocation.commandPool=pool; allocation.level=VK_COMMAND_BUFFER_LEVEL_PRIMARY; allocation.commandBufferCount=1;
  VkDescriptorPoolSize size{VK_DESCRIPTOR_TYPE_STORAGE_BUFFER,4*capacity};
  VkDescriptorPoolCreateInfo descriptor_info{VK_STRUCTURE_TYPE_DESCRIPTOR_POOL_CREATE_INFO};
  descriptor_info.maxSets=capacity; descriptor_info.poolSizeCount=1; descriptor_info.pPoolSizes=&size;
  for (auto& slot:slots) {
    ZERO_ASSIGN(buffer,Buffer::create(ctx,parameter_stride*capacity,VK_BUFFER_USAGE_STORAGE_BUFFER_BIT));
    slot.parameters=std::move(buffer);
    ZERO_CHECK(repack_check(vkAllocateCommandBuffers(ctx.device(),&allocation,&slot.command),"vkAllocateCommandBuffers repack"));
    ZERO_CHECK(repack_check(vkCreateDescriptorPool(ctx.device(),&descriptor_info,nullptr,&slot.descriptors),"vkCreateDescriptorPool repack"));
  }
  if (ctx.timeline_semaphore_supported()) {
    VkSemaphoreTypeCreateInfo type{VK_STRUCTURE_TYPE_SEMAPHORE_TYPE_CREATE_INFO};
    type.semaphoreType=VK_SEMAPHORE_TYPE_TIMELINE;
    VkSemaphoreCreateInfo semaphore_info{VK_STRUCTURE_TYPE_SEMAPHORE_CREATE_INFO,&type};
    ZERO_CHECK(repack_check(vkCreateSemaphore(ctx.device(),&semaphore_info,nullptr,&timeline),"vkCreateSemaphore repack"));
  }
  return {};
}
Status WeightRepack::Impl::dispatch(uint32_t shader,VkBuffer source,VkDeviceSize source_size,
    const Buffer& output,const Buffer& scales,std::array<uint32_t,8> params) {
  const Job job{shader,source,source_size,output.handle(),scales.handle(),output.size(),scales.size(),params};
  ZERO_CHECK(wait_slot(batch_slot));
  ZERO_CHECK(execute(std::span(&job,1),batch_slot));
  return drain();
}
Status WeightRepack::xmx(std::span<const uint8_t> raw,const Buffer& output,uint32_t rows,
    uint32_t blocks,uint32_t experts,bool gate,bool q8,bool force_staging) {
  const uint64_t row_blocks=uint64_t(rows)*blocks;
  const uint64_t multiplier=uint64_t(experts)*(gate?2u:1u)*(q8?68u:36u);
  if ((reinterpret_cast<uintptr_t>(raw.data())&1u) || !rows || rows%(gate?4:8) || !blocks || !experts || row_blocks>SIZE_MAX/multiplier ||
      raw.size()!=row_blocks*multiplier || raw.size()>UINT32_MAX-4096u ||
      !output.handle() || output.size()<raw.size() || output.size()>impl_->ctx.properties().limits.maxStorageBufferRange)
    return failure("invalid XMX repack shape or destination");
  ZERO_CHECK(flush());
  return impl_->stream(raw,raw.size()/experts,q8?1:0,output,output,
      {0,0,rows,blocks,experts,uint32_t(gate),0,uint32_t(raw.size()/4)},force_staging);
}
Status WeightRepack::split(std::span<const uint8_t> raw,const Buffer& payload,const Buffer& scales,
    size_t first,size_t total,bool force_staging) {
  if (impl_->file) { ZERO_CHECK(queue_split(raw,payload,scales,first,total)); return flush(); }
  ZERO_CHECK(flush());
  const auto blocks=raw.size()/34;
  if ((reinterpret_cast<uintptr_t>(raw.data())&1u) || raw.empty() || raw.size()%34 || total>UINT32_MAX/32 || first>total || blocks>total-first ||
      !payload.handle() || !scales.handle() || payload.size()<total*32 || scales.size()<((total+1)/2)*4 ||
      std::max(payload.size(),scales.size())>impl_->ctx.properties().limits.maxStorageBufferRange)
    return failure("invalid dense Q8 split shape or destination");
  return impl_->stream(raw,34,2,payload,scales,
      {0,uint32_t(first),0,uint32_t(blocks),0,0,uint32_t(total),uint32_t(blocks*8)},force_staging);
}
WeightRepackStats WeightRepack::stats() const { return impl_->stats; }
Status WeightRepack::queue_xmx(std::span<const uint8_t> raw,const Buffer& output,uint32_t rows,
    uint32_t blocks,uint32_t experts,bool gate,bool q8) {
  const uint64_t row_blocks=uint64_t(rows)*blocks;
  const uint64_t multiplier=uint64_t(experts)*(gate?2u:1u)*(q8?68u:36u);
  if ((reinterpret_cast<uintptr_t>(raw.data())&1u) || !rows || rows%(gate?4:8) || !blocks || !experts ||
      row_blocks>SIZE_MAX/multiplier || raw.size()!=row_blocks*multiplier || raw.size()>UINT32_MAX-4096u ||
      !output.handle() || output.size()<raw.size() || output.size()>impl_->ctx.properties().limits.maxStorageBufferRange)
    return failure("invalid queued XMX repack shape or destination");
  return impl_->stream(raw,raw.size()/experts,q8?1:0,output,output,
      {0,0,rows,blocks,experts,uint32_t(gate),0,uint32_t(raw.size()/4)},true,true);
}
}

#pragma once
#include "weight_repack.hpp"
#include "vk_pipeline.hpp"
#include "staging_copy.hpp"
#include "staging_read.hpp"
#include "vk_staging.hpp"
#include <array>
#include <optional>

namespace zero {
struct WeightRepack::Impl {
  static constexpr uint32_t capacity=512;
  struct Job {
    uint32_t shader;
    VkBuffer source; VkDeviceSize source_size;
    VkBuffer output,scales; VkDeviceSize output_size,scales_size;
    std::array<uint32_t,8> params;
  };
  VkDeviceContext& ctx;
  const uint8_t* mapping;
  size_t length,staging_bytes;
  bool discard,writable;
  uint32_t copy_workers;
  uint64_t reclaim_below;
  const GgufFile* file=nullptr;
  VkDeviceSize alignment=0;
  VkCommandPool pool{};
  struct Slot {
    VkCommandBuffer command{};
    VkDescriptorPool descriptors{};
    Buffer parameters;
    uint64_t completion=0;
  };
  std::array<Slot,2> slots;
  VkSemaphore timeline{};
  uint64_t serial=0;
  std::array<StagingBuffer,2> staging;
  std::unique_ptr<StagingCopy> copy;
  std::unique_ptr<StagingRead> read;
  std::span<const uint8_t> reading_source;
  std::array<std::optional<ComputePipeline>,3> pipelines;
  std::vector<Job> pending;
  size_t cursor=0,batch_slot=0,parameter_stride=32;
  WeightRepackStats stats;
  Impl(VkDeviceContext& c,const uint8_t* m,size_t n,WeightRepackOptions options)
      :ctx(c),mapping(m),length(n),staging_bytes(options.staging_bytes),
       discard(options.discard_source),writable(options.writable_source),
       copy_workers(options.copy_workers),reclaim_below(options.reclaim_below) {}
  ~Impl();
  [[nodiscard]] Status initialize();
  [[nodiscard]] Status ensure_staging();
  [[nodiscard]] Status read_source(std::span<const uint8_t>,std::span<uint8_t>);
  [[nodiscard]] Status wait_slot(size_t);
  [[nodiscard]] Status drain();
  [[nodiscard]] Status submit_pending();
  [[nodiscard]] Status execute(std::span<const Job>,size_t slot);
  [[nodiscard]] Status dispatch(uint32_t shader,VkBuffer source,VkDeviceSize source_size,
      const Buffer& output,const Buffer& scales,std::array<uint32_t,8> params);
  [[nodiscard]] Status stream(std::span<const uint8_t>,size_t grain,uint32_t shader,
      const Buffer&,const Buffer&,std::array<uint32_t,8>,bool force_staging,bool deferred=false);
  [[nodiscard]] Status stage(std::span<const uint8_t>,size_t grain,uint32_t shader,
      const Buffer&,const Buffer&,std::array<uint32_t,8>);
};
inline Status repack_check(VkResult result,const char* call) {
  if (result!=VK_SUCCESS) return failure(std::string(call)+" failed: "+std::to_string(result),ErrorCode::vulkan,result);
  return {};
}
}

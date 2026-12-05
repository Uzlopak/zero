#pragma once
#include "status.hpp"
#include "vk_subgroup.hpp"
#include "gpu_cache.hpp"
#include <vulkan/vulkan.h>
#include <cstdint>
#include <functional>
#include <vector>

namespace zero {
class VulkanValidation;
class VkDeviceContext {
 public:
  VkDeviceContext();
  [[nodiscard]] static Result<VkDeviceContext> create(bool report_capabilities = true, bool cache_counters = false);
  ~VkDeviceContext();
  VkDeviceContext(const VkDeviceContext&) = delete;
  VkDeviceContext& operator=(const VkDeviceContext&) = delete;
  VkDeviceContext(VkDeviceContext&&) noexcept;
  VkDeviceContext& operator=(VkDeviceContext&&) noexcept;
  VkInstance instance() const { return instance_; }
  VkPhysicalDevice physical_device() const { return physical_; }
  VkDevice device() const { return device_; }
  VkQueue queue() const { return queue_; }
  uint32_t queue_family() const { return queue_family_; }
  uint32_t timestamp_valid_bits() const { return timestamp_valid_bits_; }
  [[nodiscard]] Result<uint32_t> memory_type(uint32_t bits, VkMemoryPropertyFlags required) const;
  VkPhysicalDeviceMemoryProperties memory_properties() const { return memory_props_; }
  VkPhysicalDeviceProperties properties() const { return properties_; }
  const ComputeSubgroupSupport& subgroup_support() const { return subgroup_support_; }
  bool external_memory_host() const { return external_memory_host_; }
  bool xmx_moe_supported() const { return xmx_moe_supported_; }
  bool xmx_int8_supported() const { return xmx_int8_supported_; }
  // 4x8-bit packed integer dot products are enabled.
  bool integer_dot_supported() const { return integer_dot_supported_; }
  bool xmx_anv_accumulator_layout() const { return xmx_anv_accumulator_layout_; }
  // VK_KHR_shader_bfloat16 with cooperative matrices and an 8x8x16 BF16 tile.
  bool xmx_bfloat16_supported() const { return xmx_bfloat16_supported_; }
  bool synchronization2_supported() const { return synchronization2_supported_; }
  bool timeline_semaphore_supported() const { return timeline_semaphore_supported_; }
  const CacheCounterCatalog& cache_counter_catalog() const { return cache_catalog_; }
  std::optional<uint32_t> cache_counter_group() const { return cache_group_; }
  [[nodiscard]] Status set_cache_counter_group(std::optional<uint32_t>);
  [[nodiscard]] Status submit_and_wait(VkCommandBuffer cmd, const std::function<Status()>& on_submitted = {});
  [[nodiscard]] Status validation_status() const;
  bool validation_enabled() const { return bool(validation_); }
 private:
  [[nodiscard]] Status initialize(bool report_capabilities, bool cache_counters);
  void swap(VkDeviceContext&) noexcept;
  VkInstance instance_{}; VkPhysicalDevice physical_{}; VkDevice device_{}; VkQueue queue_{};
  uint32_t queue_family_{}; VkPhysicalDeviceMemoryProperties memory_props_{};
  uint32_t timestamp_valid_bits_{};
  VkPhysicalDeviceProperties properties_{};
  ComputeSubgroupSupport subgroup_support_{};
  bool external_memory_host_{};
  bool xmx_moe_supported_{};
  bool xmx_int8_supported_{};
  bool integer_dot_supported_{};
  bool xmx_anv_accumulator_layout_{};
  bool xmx_bfloat16_supported_{};
  bool synchronization2_supported_{};
  bool timeline_semaphore_supported_{};
  VkFence submit_fence_{};
  CacheCounterCatalog cache_catalog_;
  std::optional<uint32_t> cache_group_;
  bool cache_lock_ = false;
  std::unique_ptr<VulkanValidation> validation_;
};
}


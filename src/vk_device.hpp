#pragma once
#include <vulkan/vulkan.h>
#include <cstdint>
#include <functional>
#include <vector>

namespace zero {
class VkDeviceContext {
 public:
  explicit VkDeviceContext(bool report_capabilities = true);
  ~VkDeviceContext();
  VkDeviceContext(const VkDeviceContext&) = delete;
  VkDeviceContext& operator=(const VkDeviceContext&) = delete;
  VkInstance instance() const { return instance_; }
  VkPhysicalDevice physical_device() const { return physical_; }
  VkDevice device() const { return device_; }
  VkQueue queue() const { return queue_; }
  uint32_t queue_family() const { return queue_family_; }
  uint32_t timestamp_valid_bits() const { return timestamp_valid_bits_; }
  uint32_t memory_type(uint32_t bits, VkMemoryPropertyFlags required) const;
  VkPhysicalDeviceMemoryProperties memory_properties() const { return memory_props_; }
  VkPhysicalDeviceProperties properties() const { return properties_; }
  bool external_memory_host() const { return external_memory_host_; }
  bool xmx_moe_supported() const { return xmx_moe_supported_; }
  bool xmx_int8_supported() const { return xmx_int8_supported_; }
  bool xmx_anv_accumulator_layout() const { return xmx_anv_accumulator_layout_; }
  bool synchronization2_supported() const { return synchronization2_supported_; }
  void submit_and_wait(VkCommandBuffer cmd, const std::function<void()>& on_submitted = {});
 private:
  VkInstance instance_{}; VkPhysicalDevice physical_{}; VkDevice device_{}; VkQueue queue_{};
  uint32_t queue_family_{}; VkPhysicalDeviceMemoryProperties memory_props_{};
  uint32_t timestamp_valid_bits_{};
  VkPhysicalDeviceProperties properties_{};
  bool external_memory_host_{};
  bool xmx_moe_supported_{};
  bool xmx_int8_supported_{};
  bool xmx_anv_accumulator_layout_{};
  bool synchronization2_supported_{};
  VkFence submit_fence_{};
};
}


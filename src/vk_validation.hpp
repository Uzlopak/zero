#pragma once
#include "status.hpp"
#include <vulkan/vulkan.h>
#include <array>
#include <mutex>

namespace zero {
[[nodiscard]] Result<bool> validation_requested(const char* setting);

// The heap address stays stable across context moves. Detach the messenger
// before destroying the instance, keeping callback state alive through teardown.
class VulkanValidation {
 public:
  [[nodiscard]] static Result<std::unique_ptr<VulkanValidation>> create(const char* setting);
  ~VulkanValidation();
  void configure(VkInstanceCreateInfo&);
  [[nodiscard]] Status attach(VkInstance);
  void detach();
  [[nodiscard]] Status status() const;
 private:
  VulkanValidation()=default;
  static VKAPI_ATTR VkBool32 VKAPI_CALL report(VkDebugUtilsMessageSeverityFlagBitsEXT,
      VkDebugUtilsMessageTypeFlagsEXT,const VkDebugUtilsMessengerCallbackDataEXT*,void*);
  VkInstance instance_{};
  VkDebugUtilsMessengerEXT messenger_{};
  PFN_vkDestroyDebugUtilsMessengerEXT destroy_{};
  VkDebugUtilsMessengerCreateInfoEXT debug_{};
  VkValidationFeaturesEXT features_{};
  VkValidationFeatureEnableEXT synchronization_=VK_VALIDATION_FEATURE_ENABLE_SYNCHRONIZATION_VALIDATION_EXT;
  const char* layer_="VK_LAYER_KHRONOS_validation";
  const std::array<const char*,2> extensions_{VK_EXT_DEBUG_UTILS_EXTENSION_NAME,VK_EXT_VALIDATION_FEATURES_EXTENSION_NAME};
  mutable std::mutex mutex_;
  std::string first_error_;
};
}

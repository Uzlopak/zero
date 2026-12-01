#include "vk_validation.hpp"
#include <algorithm>
#include <array>
#include <iostream>
#include <vector>

namespace zero {
namespace {
template<class T,class Query>
[[nodiscard]] Result<std::vector<T>> enumerate(Query query,const char* operation) {
  for (uint32_t attempt=0;attempt<4;++attempt) {
    uint32_t count=0;
    auto result=query(&count,nullptr);
    if (result!=VK_SUCCESS && result!=VK_INCOMPLETE)
      return failure(std::string(operation)+" failed: "+std::to_string(result),ErrorCode::vulkan,int32_t(result));
    if (!count) return std::vector<T>{};
    std::vector<T> values(count);
    result=query(&count,values.data());
    if (result!=VK_SUCCESS && result!=VK_INCOMPLETE)
      return failure(std::string(operation)+" failed: "+std::to_string(result),ErrorCode::vulkan,int32_t(result));
    if (count>values.size()) return failure("validation enumeration count exceeded capacity",ErrorCode::vulkan);
    if (result==VK_SUCCESS) { values.resize(count); return values; }
  }
  return failure(std::string(operation)+" did not stabilize",ErrorCode::vulkan);
}
}
Result<bool> validation_requested(const char* setting) {
  if (!setting) return false;
  ZERO_ASSIGN(value,parse_number<uint32_t>(setting,"ZERO_VK_VALIDATION"));
  if (value>1) return failure("ZERO_VK_VALIDATION must be 0 or 1");
  return value==1;
}
Result<std::unique_ptr<VulkanValidation>> VulkanValidation::create(const char* setting) {
  ZERO_ASSIGN(enabled,validation_requested(setting));
  if (!enabled) return std::unique_ptr<VulkanValidation>{};
  auto validation=std::unique_ptr<VulkanValidation>(new VulkanValidation);
  ZERO_ASSIGN(layers,enumerate<VkLayerProperties>([](uint32_t* count,VkLayerProperties* values) {
    return vkEnumerateInstanceLayerProperties(count,values);
  },"enumerate instance layers"));
  if (!std::ranges::any_of(layers,[&](const auto& layer) { return std::string_view(layer.layerName)==validation->layer_; }))
    return failure("ZERO_VK_VALIDATION requires VK_LAYER_KHRONOS_validation; install the Vulkan validation layer",ErrorCode::unsupported);
  ZERO_ASSIGN(extensions,enumerate<VkExtensionProperties>([&](uint32_t* count,VkExtensionProperties* values) {
    return vkEnumerateInstanceExtensionProperties(validation->layer_,count,values);
  },"enumerate validation extensions"));
  for (const char* required:validation->extensions_)
    if (!std::ranges::any_of(extensions,[&](const auto& extension) { return std::string_view(extension.extensionName)==required; }))
      return failure(std::string("validation layer lacks ")+required,ErrorCode::unsupported);
  validation->features_.sType=VK_STRUCTURE_TYPE_VALIDATION_FEATURES_EXT;
  validation->features_.enabledValidationFeatureCount=1;
  validation->features_.pEnabledValidationFeatures=&validation->synchronization_;
  validation->debug_.sType=VK_STRUCTURE_TYPE_DEBUG_UTILS_MESSENGER_CREATE_INFO_EXT;
  validation->debug_.messageSeverity=VK_DEBUG_UTILS_MESSAGE_SEVERITY_WARNING_BIT_EXT|VK_DEBUG_UTILS_MESSAGE_SEVERITY_ERROR_BIT_EXT;
  validation->debug_.messageType=VK_DEBUG_UTILS_MESSAGE_TYPE_GENERAL_BIT_EXT|VK_DEBUG_UTILS_MESSAGE_TYPE_VALIDATION_BIT_EXT|
      VK_DEBUG_UTILS_MESSAGE_TYPE_PERFORMANCE_BIT_EXT;
  validation->debug_.pfnUserCallback=report;
  validation->debug_.pUserData=validation.get();
  return validation;
}
void VulkanValidation::configure(VkInstanceCreateInfo& info) {
  features_.pNext=info.pNext;
  debug_.pNext=&features_;
  info.pNext=&debug_;
  info.enabledLayerCount=1; info.ppEnabledLayerNames=&layer_;
  info.enabledExtensionCount=uint32_t(extensions_.size()); info.ppEnabledExtensionNames=extensions_.data();
}
Status VulkanValidation::attach(VkInstance instance) {
  if (!instance || instance_) return failure("validation messenger requires a new live instance");
  const auto create=reinterpret_cast<PFN_vkCreateDebugUtilsMessengerEXT>(vkGetInstanceProcAddr(instance,"vkCreateDebugUtilsMessengerEXT"));
  destroy_=reinterpret_cast<PFN_vkDestroyDebugUtilsMessengerEXT>(vkGetInstanceProcAddr(instance,"vkDestroyDebugUtilsMessengerEXT"));
  if (!create || !destroy_) return failure("validation debug messenger entry points unavailable",ErrorCode::unsupported);
  auto info=debug_; info.pNext=nullptr;
  const auto result=create(instance,&info,nullptr,&messenger_);
  if (result!=VK_SUCCESS) return failure("create validation messenger failed: "+std::to_string(result),ErrorCode::vulkan,int32_t(result));
  instance_=instance;
  return status();
}
VulkanValidation::~VulkanValidation() {
  detach();
}
void VulkanValidation::detach() {
  if (messenger_) destroy_(instance_,messenger_,nullptr);
  messenger_=VK_NULL_HANDLE;
  instance_=VK_NULL_HANDLE;
}
VkBool32 VulkanValidation::report(VkDebugUtilsMessageSeverityFlagBitsEXT severity,
    VkDebugUtilsMessageTypeFlagsEXT,const VkDebugUtilsMessengerCallbackDataEXT* data,void* user) {
  if (!user || !data) return VK_FALSE;
  auto& validation=*static_cast<VulkanValidation*>(user);
  std::lock_guard lock(validation.mutex_);
  const char* message=data->pMessage ? data->pMessage : "unspecified Vulkan validation message";
  const bool error=severity&VK_DEBUG_UTILS_MESSAGE_SEVERITY_ERROR_BIT_EXT;
  if (error && validation.first_error_.empty()) validation.first_error_=message;
  std::cerr<<"[zero:validation:"<<(error?"error":"warning")<<"] "
      <<(data->pMessageIdName?data->pMessageIdName:"")<<": "<<message<<'\n';
  return VK_FALSE;
}
Status VulkanValidation::status() const {
  std::lock_guard lock(mutex_);
  if (!first_error_.empty()) return failure("Vulkan validation: "+first_error_,ErrorCode::validation);
  return {};
}
}

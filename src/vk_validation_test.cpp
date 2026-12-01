#include "vk_validation.hpp"
#include "test_support.hpp"
#include <iostream>
#include <string_view>

int main(int argc,char**) {
  using namespace zero;
  test_require(!test_value(validation_requested(nullptr)),"validation default must be off");
  test_require(!test_value(validation_requested("0")),"validation zero must be off");
  test_require(test_value(validation_requested("1")),"validation one must be on");
  for (const char* invalid:{"","2","-1","true","1x"})
    test_require(!validation_requested(invalid),"invalid validation setting accepted");
  test_require(!test_value(VulkanValidation::create("0")),"disabled validation allocated state");
  test_require(!VulkanValidation::create("bad"),"validation factory ignored invalid setting");
  if (argc==1) return 0;
  auto requested=VulkanValidation::create("1");
  if (!requested && requested.error().code==ErrorCode::unsupported) {
    std::cout<<requested.error().message<<'\n'; return 77;
  }
  auto validation=test_value(std::move(requested));
  VkInstanceCreateInfo info{}; info.sType=VK_STRUCTURE_TYPE_INSTANCE_CREATE_INFO;
  validation->configure(info);
  test_require(info.enabledLayerCount==1 && info.enabledExtensionCount==2,"validation instance configuration");
  const auto* debug=static_cast<const VkDebugUtilsMessengerCreateInfoEXT*>(info.pNext);
  test_require(debug && debug->pNext,"missing creation-time debug callback or synchronization settings");
  const auto* features=static_cast<const VkValidationFeaturesEXT*>(debug->pNext);
  test_require(features->enabledValidationFeatureCount==1 &&
      features->pEnabledValidationFeatures[0]==VK_VALIDATION_FEATURE_ENABLE_SYNCHRONIZATION_VALIDATION_EXT,
      "synchronization validation was not requested");
  VkInstance instance{};
  test_require(vkCreateInstance(&info,nullptr,&instance)==VK_SUCCESS,"validated instance creation");
  test_ok(validation->attach(instance)); test_ok(validation->status());
  const auto emit=reinterpret_cast<PFN_vkSubmitDebugUtilsMessageEXT>(
      vkGetInstanceProcAddr(instance,"vkSubmitDebugUtilsMessageEXT"));
  test_require(emit!=nullptr,"debug message injection unavailable");
  VkDebugUtilsMessengerCallbackDataEXT message{};
  message.sType=VK_STRUCTURE_TYPE_DEBUG_UTILS_MESSENGER_CALLBACK_DATA_EXT;
  message.pMessageIdName="zero-validation-test"; message.pMessage="expected callback diagnostic";
  emit(instance,VK_DEBUG_UTILS_MESSAGE_SEVERITY_WARNING_BIT_EXT,VK_DEBUG_UTILS_MESSAGE_TYPE_GENERAL_BIT_EXT,&message);
  test_ok(validation->status());
  emit(instance,VK_DEBUG_UTILS_MESSAGE_SEVERITY_ERROR_BIT_EXT,VK_DEBUG_UTILS_MESSAGE_TYPE_GENERAL_BIT_EXT,&message);
  const auto error=validation->status();
  test_require(!error && error.error().code==ErrorCode::validation &&
      error.error().message.find("expected callback diagnostic")!=std::string::npos,
      "validation error did not propagate through Status");
  validation->detach(); validation->detach();
  vkDestroyInstance(instance,nullptr);
  validation.reset();
}

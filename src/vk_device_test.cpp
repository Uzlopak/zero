#include "vk_device.hpp"
#include "test_support.hpp"
#include <algorithm>
#include <iostream>
#include <string>
#include <vector>

namespace zero {
void run_vk_device_tests() {
  VkDeviceContext inert;
  auto absent_memory = inert.memory_type(0,0);
  test_require(!absent_memory && absent_memory.error().code == ErrorCode::invalid_argument,
               "inert memory selection must return an error");
  auto absent_submit = inert.submit_and_wait(VK_NULL_HANDLE);
  test_require(!absent_submit && absent_submit.error().code == ErrorCode::invalid_argument,
               "inert submission must return an error");
  auto created = test_value(VkDeviceContext::create());
  const auto device = created.device();
  VkDeviceContext ctx(std::move(created));
  test_require(ctx.device() == device && !created.device() && !created.instance(),"device move lost ownership");
  auto p = ctx.properties();
  test_require(p.vendorID == 0x8086 && p.deviceType == VK_PHYSICAL_DEVICE_TYPE_INTEGRATED_GPU,"wrong Vulkan device");
  test_require(ctx.queue() != VK_NULL_HANDLE,"missing compute queue");
  test_ok(require_kernel_subgroup(ctx.subgroup_support(),kKernelSubgroupSize,true));
  test_require(!created.subgroup_support().size_control,"moved device retained subgroup capabilities");
  std::cout << "compute_subgroups default=" << ctx.subgroup_support().default_size
      << " min=" << ctx.subgroup_support().min_size << " max=" << ctx.subgroup_support().max_size
      << " requested=" << kKernelSubgroupSize << '\n';
  (void)test_value(ctx.memory_type(~0u,VK_MEMORY_PROPERTY_HOST_VISIBLE_BIT |
      VK_MEMORY_PROPERTY_HOST_COHERENT_BIT | VK_MEMORY_PROPERTY_DEVICE_LOCAL_BIT));
  auto impossible = ctx.memory_type(0,0);
  test_require(!impossible && impossible.error().code == ErrorCode::invalid_argument,"empty memory mask accepted");
  auto unsupported = ctx.memory_type(~0u,~VkMemoryPropertyFlags{0});
  test_require(!unsupported && unsupported.error().code == ErrorCode::unsupported,"impossible memory flags accepted");

  uint32_t count = 0;
  test_require(vkEnumerateDeviceExtensionProperties(ctx.physical_device(),nullptr,&count,nullptr) == VK_SUCCESS,
               "could not enumerate device extensions");
  std::vector<VkExtensionProperties> extensions(count);
  test_require(vkEnumerateDeviceExtensionProperties(ctx.physical_device(),nullptr,&count,extensions.data()) == VK_SUCCESS,
               "could not read device extensions");
  bool available = false;
  for (const auto& extension : extensions)
    available |= std::string(extension.extensionName) == VK_KHR_COOPERATIVE_MATRIX_EXTENSION_NAME;
  if (available) {
    auto query = reinterpret_cast<PFN_vkGetPhysicalDeviceCooperativeMatrixPropertiesKHR>(
        vkGetInstanceProcAddr(ctx.instance(),"vkGetPhysicalDeviceCooperativeMatrixPropertiesKHR"));
    test_require(query != nullptr,"cooperative matrix extension has no query entry point");
    uint32_t size = 0;
    VkResult result = query(ctx.physical_device(),&size,nullptr);
    if (result != VK_ERROR_EXTENSION_NOT_PRESENT) {
      test_require(result == VK_SUCCESS || result == VK_INCOMPLETE,"cooperative matrix count query failed");
      std::vector<VkCooperativeMatrixPropertiesKHR> properties(size,
          VkCooperativeMatrixPropertiesKHR{VK_STRUCTURE_TYPE_COOPERATIVE_MATRIX_PROPERTIES_KHR});
      if (size) {
        result = query(ctx.physical_device(),&size,properties.data());
        test_require(result == VK_SUCCESS || result == VK_INCOMPLETE,"cooperative matrix query failed");
        for (uint32_t i = 0; i < size; ++i)
          test_require(properties[i].MSize && properties[i].NSize && properties[i].KSize,"invalid matrix shape");
      }
      // The DSpark drafter multiplies native BF16 weights on XMX: an 8x8x16
      // tile of BF16 operands accumulating in FP32 at subgroup scope.
      const bool bf16_tile = std::ranges::any_of(properties, [](const VkCooperativeMatrixPropertiesKHR& m) {
        return m.MSize == 8 && m.NSize == 8 && m.KSize == 16 && m.scope == VK_SCOPE_SUBGROUP_KHR &&
               m.AType == VK_COMPONENT_TYPE_BFLOAT16_KHR && m.BType == VK_COMPONENT_TYPE_BFLOAT16_KHR &&
               m.CType == VK_COMPONENT_TYPE_FLOAT32_KHR && m.ResultType == VK_COMPONENT_TYPE_FLOAT32_KHR;
      });
      test_require(bf16_tile, "Arc 140T should list a BF16 8x8x16 cooperative matrix");
      test_require(ctx.xmx_bfloat16_supported(), "BF16 cooperative matrix not enabled");
      std::cout << "cooperative_matrix_test: properties=" << size << " bf16_8x8x16=yes PASS\n";
    }
  }
  VkCommandPool pool{};
  VkCommandPoolCreateInfo pool_info{VK_STRUCTURE_TYPE_COMMAND_POOL_CREATE_INFO};
  pool_info.queueFamilyIndex = ctx.queue_family();
  test_require(vkCreateCommandPool(ctx.device(),&pool_info,nullptr,&pool) == VK_SUCCESS,"test pool creation failed");
  VkCommandBufferAllocateInfo allocation{VK_STRUCTURE_TYPE_COMMAND_BUFFER_ALLOCATE_INFO};
  allocation.commandPool = pool; allocation.level = VK_COMMAND_BUFFER_LEVEL_PRIMARY; allocation.commandBufferCount = 1;
  VkCommandBuffer command{};
  test_require(vkAllocateCommandBuffers(ctx.device(),&allocation,&command) == VK_SUCCESS,"test command allocation failed");
  VkCommandBufferBeginInfo begin{VK_STRUCTURE_TYPE_COMMAND_BUFFER_BEGIN_INFO};
  test_require(vkBeginCommandBuffer(command,&begin) == VK_SUCCESS && vkEndCommandBuffer(command) == VK_SUCCESS,
               "empty command recording failed");
  auto callback_error = ctx.submit_and_wait(command,[]() -> Status { return failure("callback failure",ErrorCode::validation); });
  test_require(!callback_error && callback_error.error().message == "callback failure","callback error was lost");
  test_ok(ctx.submit_and_wait(command)); // The failed callback must still leave a completed, reusable fence.
  vkDestroyCommandPool(ctx.device(),pool,nullptr);
}
}

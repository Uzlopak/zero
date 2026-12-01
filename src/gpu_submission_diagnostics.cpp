#include "gpu_submission_diagnostics.hpp"

namespace zero {
Status submission_status(std::string_view operation,VkResult result,uint64_t elapsed_ms) {
  if (result==VK_SUCCESS) return {};
  std::string name;
  switch (result) {
    case VK_TIMEOUT: name="VK_TIMEOUT"; break;
    case VK_ERROR_DEVICE_LOST: name="VK_ERROR_DEVICE_LOST"; break;
    case VK_ERROR_OUT_OF_HOST_MEMORY: name="VK_ERROR_OUT_OF_HOST_MEMORY"; break;
    case VK_ERROR_OUT_OF_DEVICE_MEMORY: name="VK_ERROR_OUT_OF_DEVICE_MEMORY"; break;
    default: name="VkResult="+std::to_string(result); break;
  }
  auto message=std::string(operation)+" returned "+name+" after "+std::to_string(elapsed_ms)+" ms";
  if (result==VK_TIMEOUT)
    message+="; fence wait expired; GPU work was not cancelled";
  if (result==VK_ERROR_DEVICE_LOST)
    message+="; device lost/reset; a driver watchdog timeout is possible; check the kernel journal; "
             "recreate the Vulkan context before retrying";
  return failure(std::move(message),ErrorCode::vulkan);
}

Status submission_context(Status status,uint32_t capacity,uint32_t active,uint32_t position) {
  if (status || status.error().code!=ErrorCode::vulkan) return status;
  status.error().message="GPU submission M="+std::to_string(capacity)+" active_tokens="+std::to_string(active)+
      " context="+std::to_string(position)+".."+std::to_string(uint64_t(position)+active)+": "+status.error().message;
  return status;
}
}

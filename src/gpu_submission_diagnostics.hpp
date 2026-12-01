#pragma once
#include "status.hpp"
#include <vulkan/vulkan_core.h>
#include <cstdint>
#include <string_view>

namespace zero {
[[nodiscard]] Status submission_status(std::string_view operation,VkResult,uint64_t elapsed_ms);
[[nodiscard]] Status submission_context(Status,uint32_t capacity,uint32_t active,uint32_t position);
[[nodiscard]] std::optional<uint32_t> prefill_retry_batch(const Error&,uint32_t capacity);
}

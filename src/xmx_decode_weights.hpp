#pragma once
#include "vk_buffer.hpp"
#include <span>

namespace zero {
// Fixed NVFP4 M1 Gate/Up fixture: hidden 2304, intermediate 1152.
[[nodiscard]] Result<Buffer> upload_xmx_decode_weights(VkDeviceContext&,
    std::span<const uint8_t> raw,uint32_t experts,bool device_local=false);
}

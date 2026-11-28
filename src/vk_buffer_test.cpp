#include "vk_buffer.hpp"
#include <cstdint>
#include <stdexcept>
namespace zero {
void run_vk_buffer_tests() {
  VkDeviceContext ctx; Buffer b(ctx,4096,VK_BUFFER_USAGE_STORAGE_BUFFER_BIT|VK_BUFFER_USAGE_TRANSFER_SRC_BIT|VK_BUFFER_USAGE_TRANSFER_DST_BIT);
  if (!b.mapped() || (reinterpret_cast<uintptr_t>(b.mapped()) & 3u)) throw std::runtime_error("buffer mapping/alignment failure");
  b.data<uint32_t>()[7]=0x12345678u; if (b.data<uint32_t>()[7]!=0x12345678u) throw std::runtime_error("mapped readback failure");
}
}

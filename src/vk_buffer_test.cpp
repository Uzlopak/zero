#include "vk_buffer.hpp"
#include "vk_buffer_arena.hpp"
#include "test_support.hpp"
#include <array>
#include <cstdint>
#include <limits>
#include <utility>

namespace zero {
void run_vk_buffer_tests() {
  test_ok(validate_host_import_extent(4096,4096));
  test_ok(validate_host_import_extent(8192,4096));
  for (const auto& [available,required] : std::array<std::pair<VkDeviceSize,VkDeviceSize>,5>{{
           {4096,4097},{4096,8192},{4096,std::numeric_limits<VkDeviceSize>::max()},
           {0,4096},{4096,0}}}) {
    const auto rejected=validate_host_import_extent(available,required);
    test_require(!rejected && rejected.error().code==ErrorCode::invalid_argument,
                 "host import requirements exceed the caller-owned memory extent");
  }
  VkDeviceContext inert;
  auto bad_device = Buffer::create(inert,4096,VK_BUFFER_USAGE_STORAGE_BUFFER_BIT);
  test_require(!bad_device && bad_device.error().code == ErrorCode::invalid_argument,"inert device accepted buffer");
  Buffer empty;
  auto empty_eviction = evict_cache(inert,empty);
  test_require(!empty_eviction && empty_eviction.error().code == ErrorCode::invalid_argument,"empty eviction accepted");
  auto ctx = test_value(VkDeviceContext::create());
  auto zero = Buffer::create(ctx,0,VK_BUFFER_USAGE_STORAGE_BUFFER_BIT);
  test_require(!zero && zero.error().code == ErrorCode::invalid_argument,"zero-sized buffer accepted");
  auto bad_import = HostImportedBuffer::create(ctx,nullptr,0);
  test_require(!bad_import && bad_import.error().code == ErrorCode::invalid_argument,"zero-sized host buffer accepted");
  auto b = test_value(Buffer::create(ctx,4096,VK_BUFFER_USAGE_STORAGE_BUFFER_BIT |
      VK_BUFFER_USAGE_TRANSFER_SRC_BIT | VK_BUFFER_USAGE_TRANSFER_DST_BIT));
  test_require(b.mapped() && !(reinterpret_cast<uintptr_t>(b.mapped())&3u),"buffer mapping/alignment failure");
  b.data<uint32_t>()[7] = 0x12345678u;
  test_require(b.data<uint32_t>()[7] == 0x12345678u,"mapped readback failure");
  auto moved = std::move(b);
  test_require(!b.handle() && !b.mapped() && b.size() == 0,"buffer move left stale ownership");
  b = test_value(Buffer::create(ctx,64,VK_BUFFER_USAGE_STORAGE_BUFFER_BIT));
  b = std::move(moved);
  test_require(!moved.handle() && b.data<uint32_t>()[7] == 0x12345678u,"buffer move assignment lost contents");
  std::array<uint32_t,1025> host{};
  // Retained GPU state stays mapped but avoids CPU-cache coherency traffic.
  BufferArena arena(ctx,65536,32768);
  BufferArena::Scope active(arena);
  auto uncached = test_value(Buffer::host_uncached(ctx,64,VK_BUFFER_USAGE_STORAGE_BUFFER_BIT));
  test_require(uncached.mapped() && !uncached.pooled() &&
      !(uncached.memory_flags() & VK_MEMORY_PROPERTY_HOST_CACHED_BIT),"uncached buffer used cached memory");
  uncached.data<uint32_t>()[3] = 7;
  auto moved_uncached = std::move(uncached);
  test_require(!uncached.memory_flags() && moved_uncached.memory_flags() && moved_uncached.data<uint32_t>()[3] == 7,
      "uncached buffer move lost ownership");
  auto imported = test_value(HostImportedBuffer::create(ctx,host.data()+1,4096));
  test_require(imported.handle() && imported.size() == 4096,"host import/fallback failed");
  if (!imported.imported()) test_require(!imported.fallback_reason().empty(),"missing host fallback reason");
  auto moved_import = std::move(imported);
  test_require(!imported.handle() && imported.size() == 0 && moved_import.handle(),"host import move failed");
  auto null_source = test_value(HostImportedBuffer::create(ctx,nullptr,4096));
  test_require(!null_source.imported() && !null_source.fallback_reason().empty(),"null-source fallback changed");
  null_source = std::move(moved_import);
  test_require(!moved_import.handle() && null_source.handle(),"host buffer move assignment failed");
}
}

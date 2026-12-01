#include "vk_buffer_arena.hpp"
#include "startup_trace.hpp"
#include "test_support.hpp"
#include <algorithm>
#include <array>

int main() {
  using namespace zero;
  auto ctx=test_value(VkDeviceContext::create(false));
  StartupTrace trace;
  std::vector<Buffer> retained;
  {
    BufferArena arena(ctx,65536,32768);
    BufferArena::Scope active(arena);
    for (uint32_t i=0;i<100;++i) {
      auto b=test_value(Buffer::create(ctx,513,VK_BUFFER_USAGE_STORAGE_BUFFER_BIT|VK_BUFFER_USAGE_INDIRECT_BUFFER_BIT));
      test_require(b.pooled() && b.memory_offset()%ctx.properties().limits.minStorageBufferOffsetAlignment==0 &&
          b.memory_offset()%ctx.properties().limits.nonCoherentAtomSize==0,"arena alignment/pooling failure");
      std::fill_n(b.data<uint8_t>(),b.size(),uint8_t(i));
      retained.push_back(std::move(b));
    }
    auto large=test_value(Buffer::create(ctx,65537,VK_BUFFER_USAGE_STORAGE_BUFFER_BIT));
    test_require(!large.pooled(),"oversized arena allocation did not use dedicated memory");
  }
  // Buffers keep their backing memory alive beyond the arena and across moves.
  for (uint32_t i=0;i<retained.size();++i)
    test_require(std::all_of(retained[i].data<uint8_t>(),retained[i].data<uint8_t>()+513,
        [i](uint8_t value){return value==uint8_t(i);}),"arena ranges overlap or lifetime ended early");
  uint64_t allocations=0;
  for (const auto& event:trace.entries()) allocations+=event.metrics.allocations;
  test_require(allocations<=4,"arena still allocates driver memory per small buffer");
  auto ordinary=test_value(Buffer::create(ctx,16,VK_BUFFER_USAGE_STORAGE_BUFFER_BIT));
  test_require(!ordinary.pooled(),"arena scope leaked");
  {
    auto weights=test_value(BufferArena::device_local(ctx,65536));
    BufferArena::Scope device_scope(*weights);
    BufferArena host(ctx,65536,32768); BufferArena::Scope host_scope(host);
    auto a=test_value(Buffer::device_local(ctx,32768,VK_BUFFER_USAGE_STORAGE_BUFFER_BIT));
    auto b=test_value(Buffer::device_local(ctx,32768,VK_BUFFER_USAGE_STORAGE_BUFFER_BIT));
    test_require(a.pooled() && b.pooled() && !a.mapped() && !b.mapped() &&
        a.memory_offset()==0 && b.memory_offset()>=32768,"device slabs overlap or expose a CPU map");
    auto mapped=test_value(Buffer::create(ctx,32,VK_BUFFER_USAGE_STORAGE_BUFFER_BIT));
    test_require(mapped.pooled() && mapped.mapped(),"host scope shadowed device slab scope");
    retained.push_back(std::move(a));
  }
  test_require(retained.back().handle() && !retained.back().mapped(),"device slab did not survive its arena");
  {
    // Large weight buffers need their own planned backing even when the arena's
    // preferred slab is smaller. They must still use allocation lookahead.
    const std::array<VkDeviceSize,3> sizes{98304,98304,16384};
    auto weights=test_value(BufferArena::device_local(ctx,65536,sizes));
    BufferArena::Scope active(*weights);
    for (auto bytes:sizes) {
      auto buffer=test_value(Buffer::device_local(ctx,bytes,VK_BUFFER_USAGE_STORAGE_BUFFER_BIT));
      test_require(buffer.pooled(),"oversized weight bypassed the planned allocation worker");
    }
  }
  {
    StartupTrace unused;
    const std::array<VkDeviceSize,2> sizes{65536,65536};
    {
      auto weights=test_value(BufferArena::device_local(ctx,65536,sizes));
      BufferArena::Scope active(*weights);
      retained.push_back(test_value(Buffer::device_local(ctx,sizes[0],VK_BUFFER_USAGE_STORAGE_BUFFER_BIT)));
    }
    test_require(retained.back().handle() && std::ranges::any_of(unused.entries(),[](const auto& event) {
      return event.name=="Release unused prefetched weight slab" && event.metrics.allocations==1;
    }),"arena destruction did not join and release unused allocation lookahead");
  }
  {
    StartupTrace sizing;
    const std::array<VkDeviceSize,4> sizes{17000,25000,19000,5000};
    auto weights=test_value(BufferArena::device_local(ctx,65536,sizes));
    uint64_t upfront=0;
    for (const auto& event:sizing.entries()) upfront+=event.metrics.allocations;
    test_require(upfront==0,"slab lookahead eagerly allocated all model weights");
    BufferArena::Scope active(*weights);
    uint64_t required=0;
    std::vector<Buffer> buffers;
    for (auto bytes:sizes) {
      buffers.push_back(test_value(Buffer::device_local(ctx,bytes,VK_BUFFER_USAGE_STORAGE_BUFFER_BIT)));
      VkMemoryRequirements req{}; vkGetBufferMemoryRequirements(ctx.device(),buffers.back().handle(),&req);
      required+=req.size;
    }
    uint64_t allocated=0,slabs=0;
    for (const auto& event:sizing.entries()) { allocated+=event.metrics.allocated_bytes; slabs+=event.metrics.allocations; }
    test_require(slabs==2 && allocated>=required && allocated-required<4096,
        "planned slab tails retained unused capacity");
    test_require(std::ranges::any_of(sizing.entries(),[](const auto& event) {
      return event.name=="Acquire prefetched weight slab" && event.metrics.allocations==1;
    }),"planned next slab was allocated synchronously inside weight loading");
    auto unexpected=Buffer::device_local(ctx,65536,VK_BUFFER_USAGE_STORAGE_BUFFER_BIT);
    test_require(!unexpected,"planned arena silently allocated an unplanned weight slab");
  }
}

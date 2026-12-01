#include "vk_staging.hpp"
#include "test_support.hpp"
#include <algorithm>
#include <iostream>

int main() {
  using namespace zero;
  constexpr auto visible=VK_MEMORY_PROPERTY_HOST_VISIBLE_BIT;
  constexpr auto coherent=VK_MEMORY_PROPERTY_HOST_COHERENT_BIT;
  constexpr auto cached=VK_MEMORY_PROPERTY_HOST_CACHED_BIT;
  VkPhysicalDeviceMemoryProperties memory{};
  memory.memoryTypeCount=4;
  memory.memoryTypes[0].propertyFlags=visible|coherent;
  memory.memoryTypes[1].propertyFlags=visible|cached;
  memory.memoryTypes[2].propertyFlags=visible|cached|coherent;
  memory.memoryTypes[3].propertyFlags=VK_MEMORY_PROPERTY_DEVICE_LOCAL_BIT;
  test_require(test_value(detail::staging_memory_type(memory,15))==2,"cached coherent preference lost");
  test_require(test_value(detail::staging_memory_type(memory,3))==1,"cached noncoherent type lost to WC fallback");
  test_require(test_value(detail::staging_memory_type(memory,1))==0,"coherent fallback unavailable");
  test_require(!detail::staging_memory_type(memory,8),"staging selected device-only memory");
  test_require(!detail::staging_memory_type(memory,0),"empty compatibility mask accepted");
  memory.memoryTypes[0].propertyFlags=visible;
  test_require(!detail::staging_memory_type(memory,1),"uncached noncoherent fallback accepted");
  const auto middle=test_value(detail::staging_flush_range(4096,256,257,260));
  test_require(middle.offset==256 && middle.size==512,"flush did not cover both partial atoms");
  const auto aligned=test_value(detail::staging_flush_range(4096,256,512,256));
  test_require(aligned.offset==512 && aligned.size==256,"aligned flush changed extent");
  const auto tail=test_value(detail::staging_flush_range(1000,256,900,100));
  test_require(tail.offset==768 && tail.size==232,"allocation tail must permit a partial final atom");
  const auto large=test_value(detail::staging_flush_range(UINT64_MAX,256,UINT64_MAX-8,8));
  test_require(large.offset==UINT64_MAX-255 && large.size==255,"flush alignment overflowed");
  test_require(!detail::staging_flush_range(4096,0,1,1),"zero atom accepted");
  test_require(!detail::staging_flush_range(4096,3,1,1),"non-power-of-two atom accepted");
  test_require(!detail::staging_flush_range(4096,256,4090,7),"out-of-allocation flush accepted");
  test_require(!detail::staging_flush_range(4096,256,UINT64_MAX,2),"overflowing flush accepted");
  auto ctx=test_value(VkDeviceContext::create(false));
  StagingBuffer empty;
  test_require(!empty.flush_written(0,0),"empty staging storage accepted a flush");
  test_require(!StagingBuffer::create(ctx,0),"zero staging allocation accepted");
  auto slot=test_value(StagingBuffer::create(ctx,4099));
  VkMemoryRequirements req{};
  vkGetBufferMemoryRequirements(ctx.device(),slot.handle(),&req);
  const auto types=ctx.memory_properties();
  const auto selected=test_value(detail::staging_memory_type(types,req.memoryTypeBits));
  test_require(slot.properties()==types.memoryTypes[selected].propertyFlags,"allocation ignored staging policy");
  const auto old_flags=visible|coherent|VK_MEMORY_PROPERTY_DEVICE_LOCAL_BIT;
  auto old_type=ctx.memory_type(req.memoryTypeBits,old_flags|cached);
  if (!old_type) old_type=ctx.memory_type(req.memoryTypeBits,old_flags);
  std::cout<<"staging_memory_type="<<selected<<" flags="<<slot.properties()
      <<" legacy_memory_type="<<(old_type?std::to_string(*old_type):"unavailable")<<'\n';
  std::fill_n(slot.data<uint8_t>(),slot.size(),uint8_t(0x5a));
  test_ok(slot.flush_written(17,257));
  test_ok(slot.flush_written(4097,2));
  test_ok(slot.flush_written(slot.size(),0));
  test_require(!slot.flush_written(4098,2),"flush escaped the logical buffer");
  auto moved=std::move(slot);
  test_require(!slot.handle() && !slot.flush_written(0,1),"moved staging owner retained allocation");
  test_ok(moved.flush_written(0,moved.size()));
  empty=std::move(moved);
  test_ok(empty.flush_written(1,1));
  test_require(empty.data<uint8_t>()[4098]==0x5a,"staging move lost mapped bytes");
}

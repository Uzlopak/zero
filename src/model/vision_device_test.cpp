#include "core/test_support.hpp"
#include "model/vision_cache_identity.hpp"
#include "ze/buffer.hpp"
#include <array>

int main() {
  using namespace zero;
  const auto scope=std::make_shared<const VisionCacheScope>(VisionTokens{1,2,3},2u,2048u,16u);
  const std::array<int32_t,6> tokens{1,2,3,1,2,3};
  const std::array<VisionGrid,2> grids{{{1,1},{1,1}}};
  auto prompt=test_value(vision_prompt(tokens,scope->markers,grids,16));
  std::vector<ImageBytes> request{{10,11},{10,11}};
  auto keys=vision_keys(std::move(request));
  test_require(request.empty(),"release all original attachments before queuing");
  test_require(keys[0]==keys[1],"duplicate compressed images share backing storage");
  test_require(!VisionCacheEntry::create_shared(scope,std::move(prompt),keys),"reject missing device rows");
  prompt.device=std::make_shared<VisionDeviceRows>();
  test_require(!VisionCacheEntry::create_shared(scope,std::move(prompt),keys),"reject empty device leases");
  const auto same=vision_keys({{10,11},{10,11}});
  VisionIdentity a,b;
  a.images=std::make_shared<const VisionKeys>(keys);
  b.images=std::make_shared<const VisionKeys>(same);
  test_require(a==b,"identity compares compressed bytes across owners");
  b.images=std::make_shared<const VisionKeys>(vision_keys({{10,11},{10,12}}));
  test_require(a!=b,"changed image bytes invalidate the visual prefix");

  // Device rows: one buffer per image, of vision_device_width floats for each cell of its grid.
  auto rows=std::make_shared<VisionDeviceRows>();
  rows->context=test_value(ZeContext::create(false));
  const auto buffer=[&](size_t floats) {
    return std::make_shared<const ZeBuffer>(
        test_value(ZeBuffer::create(*rows->context,floats*sizeof(float),ZeMemory::device)));
  };
  const auto device_entry=[&](std::vector<std::shared_ptr<const ZeBuffer>> buffers) {
    auto plan=test_value(vision_prompt(tokens,scope->markers,grids,16));
    auto held=std::make_shared<VisionDeviceRows>(*rows);
    held->buffers=std::move(buffers);
    plan.device=std::move(held);
    return VisionCacheEntry::create_shared(scope,std::move(plan),keys);
  };
  const auto row=buffer(vision_device_width);
  test_require(!device_entry({row,buffer(vision_device_width-1)}),"a buffer shorter than its grid was accepted");
  test_require(!device_entry({row,buffer(2*vision_device_width)}),"a buffer longer than its grid was accepted");
  test_require(!device_entry({row}),"an image without rows was accepted");
  auto entry=test_value(device_entry({row,row}));
  const auto lease=std::move(entry).release();
  test_require(lease.prompt && lease.prompt->device->buffers.size()==2 && scope->retained==lease.retained_bytes,
               "a device prompt was not retained");
}

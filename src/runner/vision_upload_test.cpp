#include "core/test_support.hpp"
#include "runner/vision_upload.hpp"
#include <array>

int main() {
  using namespace zero;
  std::shared_ptr<ZeContext> ctx=test_value(ZeContext::create());
  const std::array<int32_t,9> input{1,2,3,1,2,3,1,2,3};
  const std::array<VisionGrid,3> grids{{{2,1},{1,1},{2,1}}};
  auto prompt=test_value(vision_prompt(input,{1,2,3},grids,16));
  const auto original=prompt.positions;
  auto device=std::make_shared<VisionDeviceRows>();
  device->context=ctx;
  auto make=[&](size_t rows) {
    return std::make_shared<ZeBuffer>(test_value(ZeBuffer::create(*ctx,rows*2048*4,ZeMemory::device_unfilled)));
  };
  auto a=make(2),b=make(1);
  device->buffers={a,b,a};
  prompt.device=device;
  auto upload=test_value(plan_vision_upload(*ctx,prompt,5));
  test_require(upload.bytes==3*2048*4 && upload.unique.size()==2,"upload each allocation once");
  test_require(upload.remapped[8].row==1 && upload.remapped[9].row==2 && prompt.positions==original,
               "preserve logical positions and reuse first physical rows");
  device->buffers.back()=make(2);
  test_require(test_value(plan_vision_upload(*ctx,prompt,5)).remapped.empty(),"no extra position copy for unique images");
  device->buffers.back()=b;
  test_require(!plan_vision_upload(*ctx,prompt,5),"reject short final allocation");
  device->buffers.back()=a;
  test_require(!plan_vision_upload(*ctx,prompt,4),"reject incorrect logical extent");
  prompt.identity.spans.back().start=prompt.tokens.size();
  test_require(!plan_vision_upload(*ctx,prompt,5),"reject invalid span before copying");
}

#include "model/projection_cache.hpp"
#include "model/vision.hpp"
#include "core/test_support.hpp"

using namespace zero;
int main() {
  ProjectionCache cache(2*(2+sizeof(float)));
  const ImageBytes red{1,2},blue{2,1},green{1,3};
  const VisionGrid grid{1,1};
  const float a[]{1.f},b[]{2.f},c[]{3.f};
  cache.put(red,grid,a);
  test_require(cache.get(blue).rows.empty() && cache.get(red).grid.width==1,"exact image key and grid");
  cache.put(blue,grid,b);
  test_require(std::ranges::equal(cache.get(red).rows,a),"restore exact projected rows");
  cache.put(green,grid,c);
  test_require(cache.get(blue).rows.empty() && std::ranges::equal(cache.get(red).rows,a),"evict least recently used image");
  cache.put(blue,grid,std::vector<float>(3));
  test_require(cache.get(blue).rows.empty() && std::ranges::equal(cache.get(green).rows,c),"oversized entry bypasses cache");
  const VisionTokens markers{90,91,92};
  const std::vector<int32_t> input{1,90,91,92,2,90,91,92};
  std::vector<VisionGrid> grids{{3,2},{1,2}};
  const auto plan=test_value(vision_prompt(input,markers,grids,16));
  test_require(plan.tokens==std::vector<int32_t>{1,90,91,91,91,91,91,91,92,2,90,91,91,92},"expanded PLE IDs");
  test_require(plan.identity.spans==std::vector<VisionSpan>{{2,3,2},{11,1,2}},"physical spans identify image placement");
  const auto& p=plan.positions;
  test_require(p.size()==16 && p[1]==VisionPosition{1,1,1,0} && p[2]==VisionPosition{2,2,2,1} &&
      p[7]==VisionPosition{2,3,4,6} && p[8]==VisionPosition{5,5,5,0} && p[12]==VisionPosition{8,9,8,8} &&
      p[15]==VisionPosition{12,12,12,0},"interleaved axes, image offsets and decode positions");
  test_require(!vision_prompt(input,markers,grids,13),"expanded prompt too large");
  grids.pop_back();
  test_require(!vision_prompt(input,markers,grids,16),"missing image");
  test_require(!vision_prompt(std::vector<int32_t>{1,91,92},markers,grids,16),"unframed marker");
  grids.front()={UINT32_MAX,UINT32_MAX};
  test_require(!vision_prompt(std::span(input).first(4),markers,grids,16),"grid overflow");
  grids.front()={0,1};
  test_require(!vision_prompt(std::span(input).first(4),markers,grids,16),"empty grid");
}

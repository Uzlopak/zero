#include "core/test_support.hpp"
#include "model/projection_batch.hpp"
#include <algorithm>
#include <array>

using namespace zero;
int main() {
  const ImageBytes a{1},b{2},c{3},bad{4};
  constexpr VisionTokens markers{90,91,92};
  unsigned decodes=0,encodes=0;
  std::array<float,4> arena{};
  bool fail=false;
  // Only the two small projections fit together. A single C displaces both.
  ProjectionCache cache(2*(1+2*sizeof(float)));
  auto run=[&](std::vector<ImageBytes> images,bool encode=true,uint32_t context=40) {
    std::vector<int32_t> input;
    for (size_t i=0;i<images.size();++i) input.insert(input.end(),{90,91,92});
    decodes=encodes=0;
    auto decode=[&](size_t i)->Result<VisionGrid> {
      ++decodes;
      if (images[i]==bad) return failure("bad image");
      return images[i]==c?VisionGrid{2,1}:VisionGrid{1,1};
    };
    auto project=[&](size_t i)->Result<std::span<const float>> {
      ++encodes;
      if (fail && images[i]==b) return failure("failed projection");
      // Like mtmd, the encoder overwrites the previous output on every call.
      arena.fill(float(images[i].front()));
      return std::span(arena).first(images[i]==c?4:2);
    };
    return project_images(cache,input,markers,images,context,2,encode,decode,project);
  };
  auto count=test_value(run({a,b,a},false));
  test_require(count.embeddings.empty() && decodes==2 && !encodes,"count duplicate once");
  test_require(!run({a,bad}) && !encodes,"validate every image before encoding");
  fail=true;
  test_require(!run({a,b}) && encodes==2,"failed encode must propagate");
  fail=false;
  auto cold=test_value(run({a,b,a}));
  test_require(decodes==2 && encodes==2 && cold.tokens==count.tokens && cold.positions==count.positions &&
      cold.embeddings==std::vector<float>{1,1,2,2,1,1},"partial result cached or duplicate rows changed");
  auto warm=test_value(run({b,a,b}));
  test_require(!decodes && !encodes && warm.embeddings==std::vector<float>{2,2,1,1,2,2},"warm order");
  test_require(!run({b,a,b},true,9) && !decodes && !encodes,"cached prompt still needs room to generate");
  auto mixed=test_value(run({c,a,b,c}));
  test_require(decodes==1 && encodes==1 && mixed.embeddings==std::vector<float>{3,3,3,3,1,1,2,2,3,3,3,3},
               "a miss evicted later hits or repeated rows");
  test_require(!run({c,c},false,7) && !decodes && !encodes,"charge every cached grid against context");
  auto again=test_value(run({c,c},false));
  test_require(!decodes && !encodes && again.identity.spans==std::vector<VisionSpan>{{1,2,1},{5,2,1}},
               "cached grids need fresh positions");
  test_require(!run({}) && !run(std::vector<ImageBytes>(max_images+1,a)),"image count limits");
}

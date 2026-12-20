#include "qwen-vl/projection_batch.hpp"
#include "core/test_support.hpp"
#include <array>
#include <limits>
#include <vector>
using namespace zero;
using namespace zero::vl;
namespace {
ProjectionKey key(uint8_t v) { return std::make_shared<const ImageBytes>(ImageBytes{v}); }
std::vector<float> rows(float v) { return std::vector<float>(2048,v); }
}
int main() {
  auto cache=test_value(ProjectionCache::create(nullptr,4*(1+2048*4),8*(1+2048*4),4));
  auto a=key(1),b=key(2),c=key(3); auto hit=test_value(cache.make_host(a,{1,1},rows(1))); test_ok(cache.publish({hit}));
  constexpr VisionTokens markers{90,91,92}; unsigned decodes=0,projects=0; bool bad=true;
  auto run=[&](std::vector<ProjectionKey> images,bool encode=true) {
    std::vector<int32_t> input; for(size_t i=0;i<images.size();++i) input.insert(input.end(),{90,91,92});
    auto decode=[&](size_t)->Result<VisionGrid> {++decodes; return VisionGrid{1,1};};
    auto project=[&](size_t i,VisionGrid grid)->Result<ProjectionLease> {
      ++projects; auto values=rows(float(images[i]->front()));
      if(bad && *images[i]==*c) values.back()=std::numeric_limits<float>::quiet_NaN();
      return cache.make_host(images[i],grid,std::move(values));
    };
    return project_image_ranges(cache,input,markers,images,64,encode,decode,project);
  };
  auto count=test_value(run({a,b,b,c},false));
  test_require(projects==0 && decodes==2 && count.overlay_positions.empty() && count.ranges.size()==4 && count.ranges[0].first_row==1 && count.ranges[3].first_row==4,"count only preserves occurrences without overlay storage");
  decodes=projects=0;
  test_require(!run({a,b,c}),"last nonfinite miss fails batch");
  test_require(projects==2 && cache.lookup(*a) && !cache.lookup(*b) && !cache.lookup(*c),"failure leaves hit and publishes no misses");
  bad=false; decodes=projects=0;
  auto retry=test_value(run({a,b,c,b}));
  test_require(projects==2 && retry.ranges.size()==4 && retry.ranges[0].lease.host_rows()[0]==1 && retry.ranges[1].lease.host_rows()[0]==2,"retry recomputes both misses");
  test_require(retry.ranges[1].lease.device_rows()==nullptr && retry.ranges[1].lease.host_rows().data()==retry.ranges[3].lease.host_rows().data(),"duplicate lease shares allocation");
  for(size_t i=0;i<4;++i) test_require(retry.ranges[i].first_row==i+1 && retry.ranges[i].rows==1,"one-based logical range");
  test_require(retry.prompt.positions[1].row==1 && retry.prompt.positions[4].row==2 && retry.prompt.positions[7].row==3 && retry.prompt.positions[10].row==4,"position rows ordered");
  for(const auto& position:retry.overlay_positions) test_require(position.row==1,"overlay rows are local to each one-row lease");
  decodes=projects=0; auto warm=test_value(run({c,a,b}));
  test_require(!decodes && !projects && warm.ranges[0].lease.host_rows()[0]==3,"warm hits preserve prompt order");
  auto before=cache.stats(); test_require(!run(std::vector<ProjectionKey>{}),"empty batch rejected");
  test_require(cache.stats().resident_entries==before.resident_entries && cache.stats().resident_bytes==before.resident_bytes,"invalid request leaves cache unchanged");
}

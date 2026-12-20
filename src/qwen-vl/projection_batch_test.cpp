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
  std::array<ProjectionMiss,4> candidates{{{0,{8,12},{}},{1,{12,8},{}},{2,{2,4},{}},{3,{1,7},{}}}};
  test_require(projection_group_size(candidates)==2,"cap grouped scratch at 768 patches");
  test_require(projection_group_size(std::span(candidates).subspan(2))==1,"small attention stays separate");
  candidates[0].grid={20,15};
  test_require(projection_group_size(candidates)==1,"large image stays separate");
  test_require(projection_group_size({})==0,"empty group");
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
  auto grouped=test_value(ProjectionCache::create(nullptr));
  test_ok(grouped.publish({test_value(grouped.make_host(a,{1,1},rows(1)))}));
  std::array<ProjectionKey,4> keys{b,a,c,b};
  std::array<int32_t,12> ids{90,91,92,90,91,92,90,91,92,90,91,92};
  unsigned calls=0;
  auto group=[&](std::span<ProjectionMiss> misses)->Status {
    ++calls;
    test_require(misses.size()==2 && misses[0].index==0 && misses[1].index==2,"only ordered unique misses");
    for(auto& miss:misses)
      miss.lease=test_value(grouped.make_host(keys[miss.index],miss.grid,rows(float(miss.index))));
    if(calls==1) return failure("second image failed after first projection");
    if(calls==2) std::swap(misses[0].lease,misses[1].lease);
    return {};
  };
  auto prepare=[&](bool encode) {
    return project_image_groups(grouped,ids,markers,keys,32,encode,
        [](size_t)->Result<VisionGrid>{return VisionGrid{1,1};},group);
  };
  test_require(prepare(false) && !calls,"count never starts tower");
  test_require(!prepare(true) && !prepare(true) && grouped.stats().resident_entries==1,"group publication atomic");
  auto mixed=test_value(prepare(true));
  test_require(mixed.ranges[3].lease.host_rows().data()==mixed.ranges[0].lease.host_rows().data() &&
               mixed.ranges[2].lease.host_rows()[0]==2 && prepare(true) && calls==3,"reuse duplicate and cached rows");
}

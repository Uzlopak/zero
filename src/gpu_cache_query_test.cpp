#include "non_moe_gpu.hpp"
#include "test_support.hpp"
#include <iostream>

int main() {
  using namespace zero;
  auto ctx=test_value(VkDeviceContext::create(false,true));
  const auto& catalog=ctx.cache_counter_catalog();
  test_require(!catalog.groups.empty(),"no hardware cache counter groups");
  test_ok(ctx.set_cache_counter_group(0));
  {
    auto query=test_value(GpuCacheQuery::create(ctx,0,1));
    test_require(!query->reset(0),"empty cache query reset accepted");
    test_require(!query->reset(2),"out-of-range cache query reset accepted");
    test_ok(query->reset(1));
  }
  test_ok(ctx.set_cache_counter_group({}));
  auto input=test_value(kernel_buffer(ctx,256*sizeof(float)));
  auto a=test_value(kernel_buffer(ctx,input.size())),b=test_value(kernel_buffer(ctx,input.size()));
  auto c=test_value(kernel_buffer(ctx,input.size()));
  for (uint32_t i=0;i<256;++i) input.data<float>()[i]=float(i)*0.25f;
  auto batch=test_value(KernelBatch::create(ctx));
  test_ok(batch.add("first","block_ops",{1,256,1,1,6},{2,1,1},{{0,input},{1,input},{3,a,true}}));
  test_ok(batch.add("dependent","block_ops",{1,256,1,1,6},{2,1,1},{{0,a},{1,input},{3,b,true}}));
  test_ok(batch.add("independent","block_ops",{1,256,1,1,6},{2,1,1},{{0,input},{1,input},{3,c,true}}));
  test_ok(batch.prepare(1,true));
  test_ok(batch.run(true));
  const auto normal=test_value(batch.profile());
  test_require(normal.entries[1].dispatch==2,"fixture did not reorder replay");
  bool measured_read=false;
  for (uint32_t group=0;group<catalog.groups.size();++group) {
    test_ok(ctx.set_cache_counter_group(group));
    for (bool prefix:{false,true,false,true}) {
      if (prefix) test_ok(batch.run_prefix({},true));else test_ok(batch.run(true));
      const auto profile=test_value(batch.profile());
      test_require(profile.entries.size()==(prefix?2u:3u),"cache profile lost prefix coverage");
      for (const auto& entry:profile.entries) {
        test_require(entry.cache_counters.size()==catalog.groups[group].size(),"cache readback omitted counters");
        for (const auto& value:entry.cache_counters) {
          test_require(value.raw.has_value(),"native typed cache result lost during profile readback");
          std::cout << "D" << entry.dispatch << ' ' << value.counter.name << " bytes=" << value.value
              << ' ' << cache_counter_sample_label(value) << '\n';
          if (value.counter.name=="GPU Memory Byte Read" && value.value>0 && cache_counter_rejection(value).empty()) measured_read=true;
        }
      }
      test_require(profile.entries[1].dispatch==(prefix?1u:2u),"cache query labels lost replay IDs");
      for (uint32_t i=0;i<256;++i)
        test_require(b.data<float>()[i]==3*input.data<float>()[i],"cache profiling changed shader output");
    }
  }
  test_require(measured_read,"hardware read counter never observed shader reads");
  test_ok(ctx.set_cache_counter_group({}));test_ok(batch.run(true));
  test_require(test_value(batch.profile()).entries[0].cache_counters.empty(),"timestamp replay retained stale counters");
  test_require(!ctx.set_cache_counter_group(uint32_t(catalog.groups.size())),"invalid cache group accepted");
}

#include "kv_cache.hpp"
#include "model_gpu.hpp"
#include "gpu_state_lifecycle.hpp"
#include "test_support.hpp"
#include <algorithm>
#include <limits>

namespace {
void layout_tests() {
  using namespace zero;
  ModelConfig config{};
  config.window=1024;
  config.attention={{8,2,65,false},{8,2,65,true}};
  const auto global=test_value(plan_kv_cache(config,0,8192,64,UINT32_MAX));
  const auto sliding=test_value(plan_kv_cache(config,1,8192,64,UINT32_MAX));
  test_require(global.capacity==8192 && sliding.capacity==1087,"global/sliding capacity policy");
  test_require(global.kv_heads==2 && global.head_dim==65 && global.row_bytes==520,
      "FP32 row dimensions or byte units changed");
  test_require(global.bytes==8192*520u && sliding.bytes==1087*520u,"FP32 allocation size");
  test_require(test_value(plan_kv_cache(config,1,100,64,UINT32_MAX)).capacity==100,"short context cap");
  test_require(test_value(plan_kv_cache(config,1,8192,1,UINT32_MAX)).capacity==1024,"decode capacity");
  test_require(!plan_kv_cache(config,2,8192,64,UINT32_MAX),"invalid layer accepted");
  test_require(!plan_kv_cache(config,0,0,64,UINT32_MAX),"zero context accepted");
  test_require(!plan_kv_cache(config,0,8192,0,UINT32_MAX),"zero batch accepted");
  test_require(!plan_kv_cache(config,0,8192,INKLING_MAX_PREFILL_BATCH+1,UINT32_MAX),"oversized batch accepted");
  test_require(!plan_kv_cache(config,0,8192,64,global.bytes-1),"descriptor limit ignored");
  test_require(test_value(plan_kv_cache(config,0,8192,64,global.bytes))==global,"exact descriptor boundary");
  config.window=0;
  test_require(!plan_kv_cache(config,1,8192,64,UINT32_MAX),"zero sliding window accepted");
  config.attention[0].dim=0;
  test_require(!plan_kv_cache(config,0,8192,64,UINT32_MAX),"zero head width accepted");
  config.attention[0]={8,0,65,false};
  test_require(!plan_kv_cache(config,0,8192,64,UINT32_MAX),"zero KV heads accepted");
  config.attention[0]={8,UINT32_MAX,UINT32_MAX,false};
  test_require(!plan_kv_cache(config,0,UINT32_MAX,64,UINT64_MAX),"allocation product overflow accepted");
  config.attention[0]={8,2,1,false};
  test_require(!plan_kv_cache(config,0,UINT32_MAX,64,UINT64_MAX),"32-bit shader index overflow accepted");
  config.window=UINT32_MAX;
  test_require(test_value(plan_kv_cache(config,1,100,64,UINT32_MAX)).capacity==100,
      "window plus batch overflowed before context cap");
}

void storage_tests() {
  using namespace zero;
  auto context=test_value(VkDeviceContext::create());
  ModelConfig config{};
  config.window=3; config.taps=4; config.hidden=64;
  config.relative=8; config.extent=5;
  config.attention={{6,2,16,false},{6,2,16,true}};
  const auto layout=test_value(plan_kv_cache(config,1,32,8,context.properties().limits.maxStorageBufferRange));
  auto cache=test_value(KvCache::create(context,layout));
  test_require(cache.layout()==layout && cache.keys().size()==1280 && cache.values().size()==1280,
      "cache owners differ from planned bytes");
  test_require(cache.keys().handle()!=cache.values().handle(),"K and V alias");
  for (const Buffer* buffer:{&cache.keys(),&cache.values()})
    test_require(std::ranges::all_of(std::span(buffer->data<uint32_t>(),buffer->size()/4),
        [](uint32_t word){return word==0;}),"cache creation changed zero initialization");
  cache.keys().data<float>()[0]=1.25f;
  auto moved=std::move(cache);
  test_require(!cache.keys().handle() && !cache.values().handle() &&
      moved.keys().data<float>()[0]==1.25f && moved.values().data<float>()[0]==0,
      "cache move lost ownership or independent contents");
  auto malformed=layout; ++malformed.bytes;
  test_require(!KvCache::create(context,malformed),"inconsistent layout accepted");
  malformed=layout; malformed.capacity=0;
  test_require(!KvCache::create(context,malformed),"empty layout accepted");
  auto state=test_value(ModelState::create(context,config,1,32,8));
  test_require(state.cache.layout()==layout && state.position.data<uint32_t>()[1]==layout.capacity,
      "attention parameters and cache use different capacities");
  test_require(state.position.data<uint32_t>()[2]==3 && state.position.data<uint32_t>()[5]==1,
      "sliding attention parameters changed");
  test_require(state.convolution[0].size()==11*32*4 && state.convolution[2].size()==11*64*4,
      "cache extraction changed ShortConv retention");
  auto other=test_value(ModelState::create(context,config,1,32,8));
  state.cache.keys().data<float>()[0]=3;
  test_require(other.cache.keys().data<float>()[0]==0,"logical layer visits share cache state");
  const std::array<uint32_t,6> parameters{state.position.data<uint32_t>()[0],state.position.data<uint32_t>()[1],
      state.position.data<uint32_t>()[2],state.position.data<uint32_t>()[3],state.position.data<uint32_t>()[4],state.position.data<uint32_t>()[5]};
  for (const auto& range:state.clear_ranges())
    test_require(!(range.buffer->memory_flags()&VK_MEMORY_PROPERTY_HOST_CACHED_BIT),
        "retained state uses host-cached memory, which halves GPU clear bandwidth");
  auto lifecycle=test_value(GpuStateLifecycle::create(context,state.clear_ranges()));
  test_require(!test_value(lifecycle->zero()),"dirty model state missed by GPU scan");
  test_ok(lifecycle->clear());
  test_require(test_value(lifecycle->zero()),"model state GPU reset left retained words");
  test_require(std::equal(parameters.begin(),parameters.end(),state.position.data<uint32_t>()),
      "model state reset changed immutable attention parameters");
}
}

int main() {
  layout_tests();
  storage_tests();
}

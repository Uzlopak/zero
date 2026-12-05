#include "gpu_state_lifecycle.hpp"
#include "non_moe_gpu.hpp"
#include "test_support.hpp"
#include <algorithm>

int main() {
  using namespace zero;
  auto ctx=test_value(VkDeviceContext::create(false));
  std::vector<uint32_t> initial(521,0xa5a5a5a5);
  auto a=test_value(kernel_upload<uint32_t>(ctx,initial));
  auto b=test_value(kernel_upload<uint32_t>(ctx,initial));
  const std::array ranges{GpuClearRange{&a,4,519*4},GpuClearRange{&b,0,b.size()}};
  auto life=test_value(GpuStateLifecycle::create(ctx,ranges));
  test_require(!test_value(life->zero()),"nonzero state missed");
  test_ok(life->clear());
  test_require(test_value(life->zero()),"GPU clear left nonzero words");
  test_require(a.data<uint32_t>()[0]==initial[0] && a.data<uint32_t>()[520]==initial[520],
      "clear overwrote adjacent guards");
  for (uint32_t i=1;i<520;++i) test_require(a.data<uint32_t>()[i]==0,"clear missed tail");
  // A raw signed-zero FP32 bit pattern is nonzero state, too.
  a.data<uint32_t>()[519]=0x80000000;
  test_require(!test_value(life->zero()),"scan interpreted words as floats");
  test_ok(life->clear());
  test_require(test_value(life->zero()),"reused clear graph failed");
  // GPU producer -> scan -> clear -> GPU consumer spans separate synchronous
  // submissions. Test publication through device reads, not only mapped data.
  auto poison=test_value(kernel_upload<uint32_t>(ctx,initial));
  auto readback=test_value(kernel_upload<uint32_t>(ctx,initial));
  auto producer=test_value(KernelBatch::create(ctx)),consumer=test_value(KernelBatch::create(ctx));
  test_ok(producer.add("GPU dirty state","block_ops",{1,521,1,1,7},{5,1,1},{{0,poison},{3,b,true}}));
  test_ok(consumer.add("GPU read cleared state","block_ops",{1,521,1,1,7},{5,1,1},{{0,b},{3,readback,true}}));
  test_ok(producer.prepare(0,true));test_ok(consumer.prepare(0,true));
  test_ok(producer.run());test_require(!test_value(life->zero()),"GPU writer was not visible to scan");
  test_ok(life->clear());test_ok(consumer.run());
  test_require(std::all_of(readback.data<uint32_t>(),readback.data<uint32_t>()+521,
      [](uint32_t value){return value==0;}),"GPU consumer missed the published clear");
  auto empty=test_value(GpuStateLifecycle::create(ctx,{}));
  test_ok(empty->clear());
  test_require(test_value(empty->zero()),"empty state is not clear");
  for (const auto range:{GpuClearRange{nullptr,0,4},GpuClearRange{&a,1,4},
      GpuClearRange{&a,0,3},GpuClearRange{&a,a.size(),4},GpuClearRange{&a,0,0}})
    test_require(!GpuStateLifecycle::create(ctx,std::span(&range,1)),"invalid range accepted");
}

// Grouping a batch's routes by expert (lists and their tile starts), against the same grouping on the CPU.
#include "runner/kernel.hpp"
#include "runner/test_support.hpp"
#include "ze/batch.hpp"

#include <algorithm>

int main(int argc, char** argv) {
  using namespace zero;
  test_require(argc==2,"usage: qwen4_ze_group_test KERNEL_DIR");
  auto context=test_value(ZeContext::create());
  const auto group=test_value(Qwen4ZeKernel::load(*context,argv[1],"moe_group"));
  // 600 tokens span several of the kernel's windows of 256 (the last one partial).
  constexpr uint32_t experts=256, used=8, capacity=600, stride=2*used;
  std::mt19937 rng(23);
  // Each token's record is `used` distinct experts followed by their weights; the first expert is
  // shared by all tokens so one list is full.
  std::vector<uint32_t> routes(size_t(capacity)*stride,0);
  for (uint32_t t=0;t<capacity;++t) {
    std::vector<uint32_t> ids(experts-1);
    for (uint32_t e=0;e<ids.size();++e) ids[e]=e+1;
    std::ranges::shuffle(ids,rng);
    for (uint32_t s=0;s<used;++s) routes[t*stride+s]=s==t%used?0:ids[s];
  }
  const auto in=qwen4_test_upload(*context,routes);
  auto counts=test_value(ZeBuffer::create(*context,experts*4));
  auto order=test_value(ZeBuffer::create(*context,size_t(experts)*capacity*4));
  auto starts=test_value(ZeBuffer::create(*context,experts*4));
  for (const uint32_t tokens:{capacity,uint32_t(257),uint32_t(37),uint32_t(1)}) {
    const auto live=qwen4_test_upload(*context,std::vector<uint32_t>{tokens});
    auto batch=test_value(ZeBatch::create(*context,1));
    // One work-group, a work-item per expert.
    test_ok(batch.add("moe_group",group.kernel,{1,1,1},{experts,1,1},
        {in,counts,order,starts,live,ZeArg::u32(used),ZeArg::u32(capacity)}));
    test_ok(batch.prepare());
    test_ok(batch.run());
    uint32_t start=0;
    for (uint32_t e=0;e<experts;++e) {
      std::vector<uint32_t> want;
      for (uint32_t t=0;t<tokens;++t)
        for (uint32_t s=0;s<used;++s)
          if (routes[t*stride+s]==e) want.push_back(t*used+s);
      test_require(counts.data<uint32_t>()[e]==want.size(),"wrong count for an expert");
      test_require(std::equal(want.begin(),want.end(),order.data<uint32_t>()+size_t(e)*capacity),
          "wrong token list for an expert");
      // Each list starts where the ones before it end, rounded up to whole tiles of 8.
      test_require(starts.data<uint32_t>()[e]==start,"wrong tile start for an expert");
      start+=(uint32_t(want.size())+7)/8*8;
    }
  }
}

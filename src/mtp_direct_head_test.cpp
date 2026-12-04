#include "mtp_direct_head.hpp"
#include "test_support.hpp"
#include <bit>
#include <cmath>
#include <iostream>
#include <limits>
#include <vector>

int main() {
  using namespace zero;
  constexpr uint32_t h=64,step=3,count=257;
  auto ctx=test_value(VkDeviceContext::create(false));
  std::vector<float> hidden(8*h),delta(h);
  for (uint32_t i=0;i<8*h;++i) hidden[i]=float(i);
  hidden[0]=std::numeric_limits<float>::quiet_NaN(); // unused anchor row
  for (uint32_t i=0;i<h;++i) delta[i]=i%2?-70000.f:70000.f;
  auto x=test_value(kernel_upload<float>(ctx,hidden));
  auto d=test_value(kernel_upload<float>(ctx,delta));
  auto y=test_value(kernel_upload<float>(ctx,std::vector<float>(h+16,1234.f)));
  std::vector<uint32_t> partials(2*count);
  for (uint32_t i=0;i<count;++i) {partials[2*i]=i+10;partials[2*i+1]=std::bit_cast<uint32_t>(-1.f);}
  partials[0]=9;partials[1]=std::bit_cast<uint32_t>(2.f);
  partials[2*(count-1)]=3;partials[2*(count-1)+1]=std::bit_cast<uint32_t>(2.f);
  auto p=test_value(kernel_upload<uint32_t>(ctx,partials));
  auto drafts=test_value(kernel_upload<int32_t>(ctx,std::vector<int32_t>(8,-9)));
  auto batch=test_value(KernelBatch::create(ctx));
  test_ok(mtp_direct_input(batch,x,d,y,step,h));
  test_ok(mtp_direct_pick(batch,p,drafts,step,count));
  test_ok(batch.prepare());test_ok(batch.run());
  for (uint32_t i=0;i<h;++i)
    test_require(y.data<float>()[i]==hidden[step*h+i]+delta[i],
        "unfolded head input was clamped, rounded to FP16 or read from the wrong row");
  for (uint32_t i=h;i<h+16;++i) test_require(y.data<float>()[i]==1234.f,"direct input overwrote a guard");
  for (uint32_t i=0;i<8;++i)
    test_require(drafts.data<int32_t>()[i]==(i==step-1?3:-9),"direct selection changed tie-breaking or another step");
  auto invalid=test_value(KernelBatch::create(ctx));
  test_require(!mtp_direct_input(invalid,x,d,y,0,h) && !mtp_direct_input(invalid,x,d,y,8,h) &&
      !mtp_direct_input(invalid,d,d,y,step,h) && !mtp_direct_pick(invalid,p,drafts,step,0) &&
      !mtp_direct_pick(invalid,p,drafts,step,count+1),"invalid direct-head buffers or step accepted");
  for (const uint32_t visible:{1u,37u,200058u}) {
    std::vector<float> logits(visible);
    double mass=0;
    for (uint32_t i=0;i<visible;++i) {
      logits[i]=i==0?2.f:-float(i%31); mass+=std::exp(double(logits[i])-2);
    }
    auto scores=test_value(kernel_upload<float>(ctx,logits));
    auto ids=test_value(kernel_upload<int32_t>(ctx,std::array<int32_t,3>{-1,-1,0}));
    auto confidence=test_value(kernel_upload<float>(ctx,std::array<float,4>{-9,-9,-9,-9}));
    auto reduction=test_value(KernelBatch::create(ctx));
    auto scratch=test_value(mtp_head_confidence(ctx,reduction,scores,ids,confidence,3,visible));
    test_ok(reduction.prepare()); test_ok(reduction.run());
    test_require(std::abs(confidence.data<float>()[2]-1/mass)<2e-6,"GPU full-vocabulary confidence");
    test_require(confidence.data<float>()[0]==-9 && confidence.data<float>()[3]==-9,"confidence guard overwritten");
    auto bad=test_value(KernelBatch::create(ctx));
    test_require(!mtp_head_confidence(ctx,bad,scores,ids,confidence,0,visible) &&
        !mtp_head_confidence(ctx,bad,scores,ids,confidence,3,visible+1),"invalid confidence shape accepted");
    for (const auto& m:reduction.measurements())
      test_require(m.diagnostics.registers<=64 && !m.diagnostics.spills && !m.diagnostics.fills,"confidence spills");
  }
  test_ok(ctx.validation_status());
  std::cout<<"unfolded_head_above_fp16_range_and_partial_ties=PASS\n";
}

#include "model_gpu.hpp"
#include "q8_codec.hpp"
#include "test_support.hpp"
#include <bit>
#include <cmath>
#include <cstdlib>
#include <limits>

int main() {
  using namespace zero;
  auto ctx=test_value(VkDeviceContext::create(false));
  if (!ctx.xmx_int8_supported() || !ctx.xmx_anv_accumulator_layout()) return 77;
  constexpr uint32_t k=2304,n=24,vocab=21;
  std::vector<uint8_t> raw(size_t(n)*(k/32)*34);
  for (uint32_t r=0;r<n;++r) for (uint32_t b=0;b<k/32;++b) {
    auto* p=raw.data()+(r*(k/32)+b)*34;p[1]=0x20;
    for (uint32_t j=0;j<32;++j) p[j+2]=uint8_t(int8_t(int((r*7+b*5+j*3)%255)-127));
  }
  const auto packed=test_value(pack_q8_rows(raw));
  const auto payload=test_value(kernel_upload<uint32_t>(ctx,packed.payload));
  const auto scales=test_value(kernel_upload<uint32_t>(ctx,packed.scales));
  // The immutable CPU fixture's finite scales are explicitly checked.
  test_require(q8_scales_are_finite(raw),"invalid finite-scale fixture");
  const ModelMatrix weights{&payload,&scales,k,n,GgufType::Q8_0,true};
  ModelConfig config;config.hidden=k;config.softcap=2.f;
  for (uint32_t rows:{4u,8u}) for (bool deferred:{false,true}) for (bool automatic:{false,true}) {
    std::vector<float> x(size_t(rows)*k);
    for (uint32_t r=0;r<rows;++r) for (uint32_t j=0;j<k;++j) x[r*k+j]=float(int((j*7+r*13)%41)-20)/127.f;
    const auto input=test_value(kernel_upload<float>(ctx,x));
    const auto step=test_value(kernel_upload<uint32_t>(ctx,std::array{0u,rows,0u,0u}));
    auto baseline=test_value(KernelBatch::create(ctx)),candidate=test_value(KernelBatch::create(ctx));
    auto control=test_value(ModelGpu::create(ctx,baseline,config,step,rows,false,false,true));
    auto gpu=test_value(ModelGpu::create(ctx,candidate,config,step,rows,false,deferred,automatic));
    test_require(setenv("ZERO_Q8_HEAD_INT8","0",1)==0,"cannot select head control");
    const auto expected=test_value(control.lm_head(input,weights,rows,vocab));
    test_require((automatic?unsetenv("ZERO_Q8_HEAD_INT8"):setenv("ZERO_Q8_HEAD_INT8","1",1))==0,
        "cannot select default or explicit INT8 head");
    const auto actual=test_value(gpu.lm_head(input,weights,rows,vocab));
    const auto a_ids=test_value(kernel_buffer(ctx,rows*4)),b_ids=test_value(kernel_buffer(ctx,rows*4));
    test_require(actual.partials && actual.partial_count,"INT8 head lost greedy partial contract");
    test_ok(baseline.add("control merge","inkling_greedy",{rows,n,vocab,expected.partial_count,INKLING_GREEDY_HEAD_MERGE},
        {1,rows,1},{{1,*expected.partials},{2,a_ids,true},{10,step}}));
    test_ok(candidate.add("INT8 merge","inkling_greedy",{rows,n,vocab,actual.partial_count,INKLING_GREEDY_HEAD_MERGE},
        {1,rows,1},{{1,*actual.partials},{2,b_ids,true},{10,step}}));
    if (deferred) {
      const auto transient=gpu.transient(std::array{actual.logits,actual.partials});
      test_value(candidate.alias_transient(transient,true));
      test_ok(gpu.materialize());
    }
    test_ok(baseline.prepare());test_ok(candidate.prepare());
    for (const auto& d:test_value(baseline.recorded_graph())->dispatches)
      test_require(d.shader!="q8_int8_batch","explicit zero did not override the INT8 default");
    const auto graph=test_value(candidate.recorded_graph());
    bool prepare=false,integer=false,fallback=false;
    for (const auto& d:graph->dispatches) {
      prepare|=d.shader=="q8_int8_batch_prepare";integer|=d.shader=="q8_int8_batch";
      fallback|=d.shader=="lm_head_q8_staged";
    }
    test_require(prepare && integer && fallback,"production graph did not select INT8 plus guarded fallback");
    for (uint32_t scenario=0;scenario<5;++scenario) {
      std::ranges::copy(x,input.data<float>());
      const uint32_t active=scenario==1?rows-1:scenario==2?0:rows;
      step.data<uint32_t>()[1]=active;
      if (scenario==3) input.data<float>()[0]=std::numeric_limits<float>::quiet_NaN();
      std::fill_n(actual.logits->data<float>(),rows*n,1234.f);std::fill_n(b_ids.data<int32_t>(),rows,-1234);
      test_ok(baseline.run());test_ok(candidate.run());
      for (uint32_t i=0;i<active*n;++i) {
        const auto a=expected.logits->data<float>()[i],b=actual.logits->data<float>()[i];
        test_require((std::isnan(a)&&std::isnan(b)) || (std::isfinite(a)&&std::isfinite(b)&&std::abs(a-b)<=2e-5),
            "production INT8 head exceeded numerical bound");
        if (scenario==3) test_require(std::bit_cast<uint32_t>(a)==std::bit_cast<uint32_t>(b),"fallback changed reference bits");
      }
      for (uint32_t r=0;r<active;++r) test_require(a_ids.data<int32_t>()[r]==b_ids.data<int32_t>()[r],"production INT8 changed winner");
      for (uint32_t i=active*n;i<rows*n;++i) test_require(actual.logits->data<float>()[i]==1234.f,"inactive output overwritten");
      for (uint32_t r=active;r<rows;++r) test_require(b_ids.data<int32_t>()[r]==-1234,"inactive ID overwritten");
    }
  }
  test_require(unsetenv("ZERO_Q8_HEAD_INT8")==0,"cannot restore head setting");
  test_ok(ctx.validation_status());
}

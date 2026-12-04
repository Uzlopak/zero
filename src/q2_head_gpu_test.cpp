#include "q2_head_gpu.hpp"
#include "q2_head_proxy.hpp"
#include "test_support.hpp"
#include "vk_subgroup.hpp"
#include <array>
#include <cmath>

int main() {
  using namespace zero;
  auto ctx=test_value(VkDeviceContext::create(false));
  if (!require_kernel_subgroup(ctx.subgroup_support(),16,true)) return 77;
  for (uint32_t k:{32u,64u,96u,2304u}) for (uint32_t n:{1u,7u,35u}) {
    std::vector<uint8_t> raw(size_t(n)*(k/32)*34);
    for (uint32_t row=0;row<n;++row) for (uint32_t g=0;g<k/32;++g) {
      auto* block=raw.data()+(size_t(row)*(k/32)+g)*34;
      block[1]=row%3==0?0xa0:0x20;
      for (uint32_t j=0;j<32;++j) block[2+j]=uint8_t(int8_t(int((row*7+g*5+j*3)%255)-127));
    }
    const auto proxy=test_value(make_q2_head_proxy(raw,k,n));
    const auto payload=test_value(kernel_upload<uint32_t>(ctx,proxy.payload));
    const auto scales=test_value(kernel_upload<uint32_t>(ctx,proxy.scales));
    const auto input=test_value(kernel_buffer(ctx,k*4));
    const auto params=test_value(kernel_upload<float>(ctx,std::array{2.f}));
    const auto output=test_value(kernel_upload<float>(ctx,std::vector<float>(n+16,1234.f)));
    const Q2HeadGpuView weights{payload,scales,k,n};
    auto batch=test_value(KernelBatch::create(ctx));
    test_ok(record_q2_head_scores(batch,weights,input,params,output,n));
    test_ok(batch.prepare());
    for (uint32_t pass=0;pass<3;++pass) {
      std::vector<float> x(k);
      for (uint32_t j=0;j<k;++j) x[j]=pass==2?0.f:float(int((j*7)%41)-20)/127.f;
      const float cap=pass==0?0.f:2.f;
      *params.data<float>()=cap;
      std::ranges::copy(x,input.data<float>());
      const auto expected=test_value(score_q2_head(proxy,x,n,cap));
      test_ok(batch.run());
      for (uint32_t row=0;row<n;++row)
        test_require(std::isfinite(output.data<float>()[row]) &&
            std::abs(output.data<float>()[row]-expected[row])<=2e-5,"Q2 GPU score differs from independent FP64 dot");
      for (uint32_t row=n;row<n+16;++row)
        test_require(output.data<float>()[row]==1234.f,"Q2 GPU score wrote output guard");
    }
    for (const auto& m:batch.measurements())
      test_require(m.diagnostics.subgroup_size==16 && m.diagnostics.register_spill_stats &&
          m.diagnostics.registers<=64 && !m.diagnostics.spills && !m.diagnostics.fills,"Q2 score resource gate");
    auto bad=test_value(KernelBatch::create(ctx));
    const auto tiny=test_value(kernel_buffer(ctx,4));
    test_require(!record_q2_head_scores(bad,weights,tiny,params,output,n) &&
        !record_q2_head_scores(bad,weights,input,params,tiny,n+1) &&
        !record_q2_head_scores(bad,weights,input,params,output,0) &&
        !record_q2_head_scores(bad,{tiny,scales,k,n},input,params,output,n),"Q2 GPU bounds accepted");
    if (n>1) test_require(!record_q2_head_scores(bad,weights,input,params,tiny,n),"Q2 short output accepted");
    test_require(!record_q2_head_scores(bad,weights,input,params,input,n),"Q2 aliased output accepted");
  }
  test_ok(ctx.validation_status());
}

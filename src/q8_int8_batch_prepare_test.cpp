#include "q8_int8_batch.hpp"
#include "test_support.hpp"
#include <array>
#include <cmath>
#include <limits>

int main() {
  using namespace zero;
  auto ctx=test_value(VkDeviceContext::create(false));
  if (!ctx.xmx_int8_supported() || !ctx.xmx_anv_accumulator_layout()) return 77;
  constexpr uint32_t k=256;
  for (uint32_t rows:{4u,8u}) {
    std::vector<float> x(size_t(rows)*k);
    for (uint32_t r=0;r<rows;++r) for (uint32_t j=0;j<k;++j)
      x[r*k+j]=std::ldexp(float(int((j*7+r*13)%41)-20)/127.f,int(r%3)-1);
    std::ranges::copy(std::array{127.f,-127.f,0.5f,-0.5f,1.5f,-1.5f,126.5f,-126.5f},x.begin());
    const auto reference=test_value(upload_q8_int8_batch(ctx,x,rows,k));
    auto encoded=test_value(upload_q8_int8_batch(ctx,x,rows,k));
    const auto input=test_value(kernel_upload<float>(ctx,x));
    const auto step=test_value(kernel_upload<uint32_t>(ctx,std::array{17u,rows,23u,31u}));
    const auto admitted=test_value(kernel_buffer(ctx,16)),fallback=test_value(kernel_buffer(ctx,16));
    auto batch=test_value(KernelBatch::create(ctx));
    test_ok(prepare_q8_int8_batch(batch,input,encoded,step,admitted,fallback));
    test_ok(batch.prepare());
    for (uint32_t scenario=0;scenario<7;++scenario) {
      std::ranges::copy(x,input.data<float>());step.data<uint32_t>()[1]=rows;
      const bool bad=scenario==1 || scenario==2 || scenario==3;
      if (scenario==1) input.data<float>()[0]=std::numeric_limits<float>::quiet_NaN();
      if (scenario==2) input.data<float>()[0]=1e30f;
      if (scenario==3) input.data<float>()[0]=1e-30f; // Use a tiny-only K32 group.
      if (scenario==3) std::fill_n(input.data<float>(),32,1e-30f);
      if (scenario==4) {
        step.data<uint32_t>()[1]=rows-1;
        input.data<float>()[(rows-1)*k]=std::numeric_limits<float>::infinity();
      }
      if (scenario==5) std::fill_n(input.data<float>(),rows*k,0.f);
      test_ok(batch.run());
      const uint32_t active=step.data<uint32_t>()[1];
      for (uint32_t j=0;j<4;++j) {
        const auto original=step.data<uint32_t>()[j];
        test_require(admitted.data<uint32_t>()[j]==(j==1 && bad?0u:original),"wrong INT8 admission header");
        test_require(fallback.data<uint32_t>()[j]==(j==1 && !bad?0u:original),"wrong fallback header");
      }
      if (!bad) {
        for (uint32_t r=0;r<rows;++r) for (uint32_t g=0;g<k/32;++g) {
          const bool zero=scenario==5 || r>=active;
          test_require(encoded.scale.data<float>()[r*(k/32)+g]==
              (zero?1.f:reference.scale.data<float>()[r*(k/32)+g]),"GPU INT8 scale differs from CPU");
          const size_t base=(size_t(r/2)*(k/32)+g)*64+(r%2)*32;
          for (uint32_t j=0;j<32;++j)
            test_require(encoded.coefficients.data<uint32_t>()[base+j]==
                (zero?0u:reference.coefficients.data<uint32_t>()[base+j]),"GPU residual planes differ from CPU");
        }
      }
    }
    auto invalid=test_value(KernelBatch::create(ctx));
    const auto tiny=test_value(kernel_buffer(ctx,4));
    test_require(!prepare_q8_int8_batch(invalid,tiny,encoded,step,admitted,fallback) &&
        !prepare_q8_int8_batch(invalid,input,encoded,step,tiny,fallback),"invalid preparation buffers accepted");
  }
  test_ok(ctx.validation_status());
}

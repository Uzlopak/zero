#include "non_moe_gpu.hpp"
#include "test_support.hpp"
#include "specialization_ids.hpp"
#include <algorithm>
#include <array>
#include <cmath>

int main() {
  using namespace zero;
  constexpr uint32_t width=64,taps=4,frames=taps-1+INKLING_EXPERT_PREFILL_BATCH;
  auto ctx=test_value(VkDeviceContext::create(false));
  auto input=test_value(kernel_buffer(ctx,64*width*4));
  auto output=test_value(kernel_buffer(ctx,64*width*4));
  auto ring=test_value(kernel_upload<float>(ctx,std::vector<float>(frames*width,0.f)));
  std::vector<float> coefficients(width*taps),history(frames*width,0.f);
  for (uint32_t i=0;i<coefficients.size();++i) coefficients[i]=float(int(i%13)-6)/32.f;
  auto weights=test_value(kernel_upload<float>(ctx,coefficients));
  auto step=test_value(kernel_buffer(ctx,16));
  auto params=test_value(kernel_upload<uint32_t>(ctx,std::array{0u,0u,0u,0u,0u,0u}));
  auto wide=test_value(KernelBatch::create(ctx)),tail=test_value(KernelBatch::create(ctx)),decode=test_value(KernelBatch::create(ctx));
  for (auto [batch,m]:{std::pair{&wide,64u},std::pair{&tail,8u},std::pair{&decode,1u}})
    test_ok(batch->add("shared ring",m==64?"shortconv_gqa_expert_prefill":"shortconv_gqa",
        {m,width,taps,1,16},{1,1,1},{{0,input},{1,weights},{3,output,true},{4,ring,true},
          {5,input},{10,step},{11,params}}));
  uint32_t past=0;
  for (uint32_t count:{64u,8u,1u,1u,8u,1u,64u,1u}) {
    auto& batch=count==64?wide:count==8?tail:decode;
    step.data<uint32_t>()[0]=past; step.data<uint32_t>()[1]=count;
    for (uint32_t i=0;i<count*width;++i) input.data<float>()[i]=float(int((i+past*17)%97)-48)/64.f;
    std::vector<float> expected(count*width);
    for (uint32_t t=0;t<count;++t) for (uint32_t c=0;c<width;++c) {
      float sum=0;
      for (uint32_t tap=0;tap<taps;++tap) {
        const int row=int(t)+int(tap)-int(taps-1);
        const float x=row>=0?input.data<float>()[uint32_t(row)*width+c]
            : uint32_t(-row)>past?0.f:history[((past-uint32_t(-row))%frames)*width+c];
        sum=std::fma(x,coefficients[c*taps+tap],sum);
      }
      expected[t*width+c]=(input.data<float>()[t*width+c]+sum)/std::sqrt(float(taps+1));
    }
    test_ok(batch.run());
    for (uint32_t i=0;i<expected.size();++i)
      test_require(std::abs(output.data<float>()[i]-expected[i])<1e-6f,"mixed-width ShortConv read the wrong ring history");
    for (uint32_t t=0;t<count;++t)
      std::copy_n(input.data<float>()+t*width,width,history.data()+((past+t)%frames)*width);
    test_require(std::equal(history.begin(),history.end(),ring.data<float>()),"mixed-width ring publication changed slots");
    past+=count;
  }
}

#include "model_gpu.hpp"
#include "q8_codec.hpp"
#include "test_support.hpp"
#include <cmath>
#include <cstdlib>

int main() {
  using namespace zero;
  auto ctx=test_value(VkDeviceContext::create(false));
  if (!ctx.xmx_int8_supported() || !ctx.xmx_anv_accumulator_layout()) return 77;
  constexpr uint32_t rows=4,k=2304,n=24;
  std::vector<uint8_t> raw(size_t(n)*(k/32)*34,1u);
  for (size_t block=0;block<raw.size()/34;++block) {raw[block*34]=0;raw[block*34+1]=0x20;}
  raw[1]=0x7c; // Positive infinity; all coefficients in this block are +1.
  const auto packed=test_value(pack_q8_rows(raw));
  const auto payload=test_value(kernel_upload<uint32_t>(ctx,packed.payload));
  const auto scales=test_value(kernel_upload<uint32_t>(ctx,packed.scales));
  const ModelMatrix weights{&payload,&scales,k,n,GgufType::Q8_0};
  const auto input=test_value(kernel_upload<float>(ctx,std::vector<float>(rows*k,1.f)));
  const auto step=test_value(kernel_upload<uint32_t>(ctx,std::array{0u,rows,0u,0u}));
  ModelConfig config;config.hidden=k;config.softcap=2.f;
  auto a=test_value(KernelBatch::create(ctx)),b=test_value(KernelBatch::create(ctx));
  auto reference=test_value(ModelGpu::create(ctx,a,config,step,rows));
  auto candidate=test_value(ModelGpu::create(ctx,b,config,step,rows));
  test_require(setenv("ZERO_Q8_HEAD_INT8","0",1)==0,"cannot select reference");
  const auto expected=test_value(reference.lm_head(input,weights,rows));
  test_require(setenv("ZERO_Q8_HEAD_INT8","1",1)==0,"cannot select experiment");
  const auto actual=test_value(candidate.lm_head(input,weights,rows));
  test_ok(a.prepare());test_ok(b.prepare());test_ok(a.run());test_ok(b.run());
  for (uint32_t r=0;r<rows;++r) {
    test_require(expected.logits->data<float>()[r*n]==2.f,"reference infinity must softcap to two");
    test_require(actual.logits->data<float>()[r*n]==2.f,"INT8 changed finite result for infinite Q8 scale");
  }
  test_require(unsetenv("ZERO_Q8_HEAD_INT8")==0,"cannot restore head setting");
  test_ok(ctx.validation_status());
}

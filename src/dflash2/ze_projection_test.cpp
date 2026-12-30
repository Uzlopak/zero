// The DFlash2 projection must keep the FP32 accumulation order of the prompt projection, dense_bf16_prefill.
#include "runner/kernel.hpp"
#include "runner/test_support.hpp"
#include "ze/batch.hpp"

#include <bit>
#include <cstring>

using namespace zero;
int main(int argc, char** argv) {
  test_require(argc==2,"usage: dflash2_ze_projection_test KERNEL_DIR");
  auto context=test_value(ZeContext::create());
  const auto original=test_value(Qwen4ZeKernel::load(*context,argv[1],"dense_bf16_prefill"));
  const auto projection=test_value(Qwen4ZeKernel::load(*context,argv[1],"dflash2_bf16"));
  const auto prefill=test_value(Qwen4ZeKernel::load(*context,argv[1],"dflash2_bf16_prefill"));
  std::mt19937 rng(37);
  const auto u=[](uint32_t v) { return ZeArg::u32(v); };
  // The last shape is the drafter's widest: the fused taps to the hidden width.
  for (const auto& [k,n]:{std::pair{2048u,256u},std::pair{6144u,256u},std::pair{10240u,256u},std::pair{10240u,2048u}}) {
    std::vector<uint16_t> weights;
    for (float f:qwen4_test_noise(rng,n*k,1.f)) weights.push_back(uint16_t(std::bit_cast<uint32_t>(f)>>16));
    const auto w=qwen4_test_upload(*context,weights);
    const auto x=qwen4_test_upload(*context,qwen4_test_noise(rng,65*k,1.f));
    for (uint32_t m:{1u,2u,3u,4u,5u,6u,7u,8u,11u,17u,64u}) {
      // The selector skips the anchor and projects the seven following rows.
      const ZeArg input(x,m==7?k*sizeof(float):0);
      const auto expected=qwen4_test_upload(*context,std::vector<float>((m+8)*n,1.f));
      // The kernel for more than eight rows of a prompt takes four output rows a thread; it must take any row count too.
      // A group of either writes 32 columns, two blocks of 16.
      for (const auto& [kernel,group]:{std::pair{&projection,256u},std::pair{&prefill,128u}}) {
        const auto actual=qwen4_test_upload(*context,std::vector<float>((m+8)*n,-1.f));
        auto batch=test_value(ZeBatch::create(*context,2));
        test_ok(batch.add("original",original.kernel,{(m+3)/4,n/64,1},{64,1,1},{input,w,expected,u(m),u(k),u(n)}));
        test_ok(batch.add("projection",kernel->kernel,{(m+7)/8,n/32,1},{group,1,1},{input,w,actual,u(m),u(k),u(n)}));
        test_ok(batch.prepare());
        test_ok(batch.run());
        test_require(std::memcmp(expected.mapped(),actual.mapped(),m*n*sizeof(float))==0,"identical projection bits");
        for (size_t i=m*n;i<(m+8)*n;++i) test_require(actual.data<float>()[i]==-1.f,"untouched tail");
      }
    }
  }
}

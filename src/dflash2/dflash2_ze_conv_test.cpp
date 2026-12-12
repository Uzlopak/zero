// dflash2_conv_ze against the CPU reference's dflash2_conv: both sides, the block's 8 rows, the released shape.
#include "dflash2/dflash2_conv.hpp"
#include "qwen4/ze/qwen4_ze_kernel.hpp"
#include "qwen4/ze/qwen4_ze_test_support.hpp"
#include "ze/ze_batch.hpp"

using namespace zero;
int main(int argc, char** argv) {
  test_require(argc==2,"usage: dflash2_ze_conv_test KERNEL_DIR");
  auto context=test_value(ZeContext::create());
  const auto conv=test_value(Qwen4ZeKernel::load(*context,argv[1],"dflash2_conv_ze"));
  constexpr uint32_t rows=8, hidden=2048, kernel=2, group=16, groups=hidden/group, width=2*kernel*groups;
  std::mt19937 rng(21);
  const auto x=qwen4_test_noise(rng,size_t(rows)*hidden,2.f), dynamic=qwen4_test_noise(rng,size_t(rows)*width,0.5f);
  const auto base=qwen4_test_noise(rng,size_t(2)*kernel*hidden,0.7f);
  const auto x_b=qwen4_test_upload(*context,x), dynamic_b=qwen4_test_upload(*context,dynamic), base_b=qwen4_test_upload(*context,base);
  const auto u=[](uint32_t v) { return ZeArg::u32(v); };
  for (uint32_t side=0;side<2;++side) {
    auto out=test_value(ZeBuffer::create(*context,size_t(rows)*hidden*4));
    auto batch=test_value(ZeBatch::create(*context,1));
    test_ok(batch.add("dflash2_conv_ze",conv.kernel,{hidden/128,rows,1},{128,1,1},
        {x_b,dynamic_b,base_b,out,u(hidden),u(kernel),u(group),u(side)}));
    test_ok(batch.prepare());
    test_ok(batch.run());
    const auto want=test_value(dflash2_conv(x,dynamic,base,rows,hidden,kernel,group,side));
    qwen4_test_close("side "+std::to_string(side),{out.data<float>(),want.size()},want);
  }
}

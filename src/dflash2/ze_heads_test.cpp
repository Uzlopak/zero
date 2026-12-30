// dflash2_heads_ze against the CPU reference's per-head q/k norm and neox rotation: q (16 heads) and k (2 heads) of
// the block's 8 rows at positions from a device word. Positions stay small: the rotation angle is FP32 on the GPU.
#include "reference/dflash2/reference_ops.hpp"
#include "runner/kernel.hpp"
#include "runner/test_support.hpp"
#include "ze/batch.hpp"

using namespace zero;
int main(int argc, char** argv) {
  test_require(argc==2,"usage: dflash2_ze_heads_test KERNEL_DIR");
  auto context=test_value(ZeContext::create());
  const auto heads_kernel=test_value(Qwen4ZeKernel::load(*context,argv[1],"dflash2_heads_ze"));
  constexpr uint32_t rows=8, dim=128;
  constexpr float epsilon=1e-6f, theta=1e7f;
  std::mt19937 rng(33);
  for (const uint32_t heads:{16u,2u}) {
    const auto x=qwen4_test_noise(rng,size_t(rows)*heads*dim,3.f);
    std::vector<float> weight(dim);
    for (float& w:weight) w=1.f+0.3f*float(int(rng()%2001)-1000)/1000.f;
    auto position=test_value(ZeBuffer::create(*context,16));
    position.data<uint32_t>()[0]=37;
    auto data=qwen4_test_upload(*context,x);
    const auto weight_b=qwen4_test_upload(*context,weight);
    auto batch=test_value(ZeBatch::create(*context,1));
    // The kernel takes two heads a group.
    test_ok(batch.add("dflash2_heads_ze",heads_kernel.kernel,{heads/2,rows,1},{256,1,1},
        {data,weight_b,position,ZeArg::u32(heads),ZeArg::f32(epsilon),ZeArg::f32(theta)}));
    test_ok(batch.prepare());
    test_ok(batch.run());
    std::vector<float> want=x;
    for (uint32_t t=0;t<rows;++t)
      prepare_heads(std::span(want).subspan(size_t(t)*heads*dim,size_t(heads)*dim),heads,dim,weight,epsilon,37+t,theta);
    qwen4_test_close(std::to_string(heads)+" heads",{data.data<float>(),want.size()},want);
    // The position is read at run time.
    position.data<uint32_t>()[0]=90;
    auto again=qwen4_test_upload(*context,x);
    auto second=test_value(ZeBatch::create(*context,1));
    test_ok(second.add("dflash2_heads_ze",heads_kernel.kernel,{heads/2,rows,1},{256,1,1},
        {again,weight_b,position,ZeArg::u32(heads),ZeArg::f32(epsilon),ZeArg::f32(theta)}));
    test_ok(second.prepare());
    test_ok(second.run());
    want=x;
    for (uint32_t t=0;t<rows;++t)
      prepare_heads(std::span(want).subspan(size_t(t)*heads*dim,size_t(heads)*dim),heads,dim,weight,epsilon,90+t,theta);
    qwen4_test_close(std::to_string(heads)+" heads, position 90",{again.data<float>(),want.size()},want);
  }
}

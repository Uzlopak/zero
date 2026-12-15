// Q4_K expert GEMV: strided inputs, partial row groups, changed routes and guarded device output.
#include "layers/dense.hpp"
#include "runner/kernel.hpp"
#include "runner/test_support.hpp"
#include "ze/batch.hpp"
#include <algorithm>
#include <array>

using namespace zero;
int main(int argc,char** argv) {
  test_require(argc==2,"usage: qwen4_ze_moe_q4k_test KERNEL_DIR");
  auto context=test_value(ZeContext::create());
  auto kernel=test_value(Qwen4ZeKernel::load(*context,argv[1],"moe_q4k"));
  test_require(kernel.kernel.info().subgroup_size==8 && kernel.kernel.info().registers==128 &&
      !kernel.kernel.info().spill_bytes && !kernel.kernel.info().private_bytes,"Q4_K resource regression");
  const auto upload=[&](const auto& values) {
    auto b=test_value(ZeBuffer::create(*context,values.size()*sizeof(values[0]),ZeMemory::device));
    test_ok(context->copy(b.mapped(),values.data(),b.size()));return b;
  };
  constexpr uint32_t experts=32,pad=32,guard=0x5ac0de00u;
  const auto u=[](uint32_t x){return ZeArg::u32(x);};
  {
    // Eight rows of unit weights. Exercise the last four columns of each
    // 64-column pair in isolation, including the carry into the next pair.
    std::vector<uint32_t> block(288,0x11111111);
    std::fill_n(block.begin(),4,0x3c003c00);
    std::fill_n(block.begin()+4,4,0);
    std::fill_n(block.begin()+8,8,0x01010101);
    std::vector<float> x(4*257);
    for (size_t slot=0;slot<4;++slot)
      std::fill_n(x.data()+slot*257+slot*64+60,4,1.f);
    auto weights=upload(block),inputs=upload(x),routes=upload(std::array<uint32_t,4>{});
    auto output=test_value(ZeBuffer::create(*context,32*sizeof(float)));
    auto batch=test_value(ZeBatch::create(*context,1));
    test_ok(batch.add("moe_q4k",kernel.kernel,{1,4,1},{128,1,1},
        {inputs,weights,routes,output,u(256),u(8),u(257)}));
    test_ok(batch.prepare());
    test_ok(batch.run());
    for (size_t i=0;i<32;++i)
      test_require(output.data<float>()[i]==4.f,"Q4_K pair contaminated another pair");
  }
  std::mt19937 rng(249);
  struct Shape { uint32_t n,k,used,stride; };
  for(const auto s:std::array{Shape{8,256,1,256},Shape{136,256,3,288},Shape{264,768,5,769},
                            Shape{2048,512,8,512},Shape{256,1024,16,1056}}) {
    auto raw=qwen4_test_blocks(rng,size_t(experts)*s.n*(s.k/256),144,{0,2},0.0002f);
    std::vector<uint8_t> packed(raw.size());
    test_ok(qwen4_ze_interleave_q4k(raw,size_t(experts)*s.n,s.k,packed));
    auto weights=upload(packed);
    auto inputs=upload(std::vector<float>(size_t(s.used)*s.stride,99.f));
    auto routes=upload(std::vector<uint32_t>(2*s.used));
    auto output=upload(std::vector<uint32_t>(size_t(s.used)*s.n+2*pad,guard));
    auto batch=test_value(ZeBatch::create(*context,1));
    test_ok(batch.add("moe_q4k",kernel.kernel,{(s.n+127)/128,s.used,1},{128,1,1},
        {inputs,weights,routes,ZeArg(output,pad*4),u(s.k),u(s.n),u(s.stride)}));
    test_ok(batch.prepare());
    for(uint32_t replay=0;replay<2;++replay) {
      auto x=qwen4_test_noise(rng,size_t(s.used)*s.stride,1.f);
      std::vector<uint32_t> ids(2*s.used);
      for(uint32_t slot=0;slot<s.used;++slot) {
        ids[slot]=(slot*7+replay*13)%experts;
        std::fill_n(x.begin()+size_t(slot)*s.stride+s.k,s.stride-s.k,99.f);
      }
      test_ok(context->copy(inputs.mapped(),x.data(),inputs.size()));
      test_ok(context->copy(routes.mapped(),ids.data(),routes.size()));
      test_ok(batch.run());
      auto host=test_value(ZeBuffer::create(*context,output.size()));
      test_ok(context->copy(host.mapped(),output.mapped(),output.size()));
      const auto* words=host.data<uint32_t>();
      for(uint32_t g=0;g<pad;++g)
        test_require(words[g]==guard && words[output.size()/4-1-g]==guard,"Q4_K crossed output guard");
      const size_t row_bytes=size_t(s.k/256)*144;
      for(uint32_t slot=0;slot<s.used;++slot) {
        const auto matrix=std::span(raw).subspan(size_t(ids[slot])*s.n*row_bytes,size_t(s.n)*row_bytes);
        const auto want=qwen4_test_mul(GgufType::Q4_K,matrix,std::span(x).subspan(size_t(slot)*s.stride,s.k),s.n);
        qwen4_test_close("Q4_K routed rows",{host.data<float>()+pad+size_t(slot)*s.n,s.n},want);
      }
    }
  }
}

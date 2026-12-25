// DeltaNet output normalization, sigmoid and projection packing in one dispatch.
#include "layers/dense.hpp"
#include "runner/kernel.hpp"
#include "runner/test_support.hpp"
#include "ze/batch.hpp"

#include <algorithm>
#include <bit>

using namespace zero;
int main(int argc,char** argv) {
  test_require(argc==2,"usage: gdn_out_q16_test KERNEL_DIR");
  auto context=test_value(ZeContext::create());
  const auto load=[&](const char* name){return test_value(Qwen4ZeKernel::load(*context,argv[1],name));};
  const auto gate=load("gdn_out_sigmoid"),pack=load("q16_pack"),fused=load("gdn_out_q16"),paired=load("gdn_out_prefill");
  for (const auto* kernel:{&fused,&paired}) {
    const auto info=kernel->kernel.info();
    test_require(info.registers==128 && info.subgroup_size==8 && !info.spill_bytes && !info.private_bytes,
        "unexpected DeltaNet + Q16 kernel resources");
  }
  const auto u=[](uint32_t x){return ZeArg::u32(x);};
  const auto dev=[&](size_t bytes){return test_value(ZeBuffer::create(*context,bytes,ZeMemory::device));};
  std::mt19937 rng(2263);
  for (const uint32_t m:{8u,24u,512u}) {
    const uint32_t heads=m==8?8:32,k=heads*128;
    auto values=qwen4_test_noise(rng,m*k,3.f);
    std::fill_n(values.data(),k,0.f);
    const auto x=qwen4_test_upload(*context,values);
    const auto z=qwen4_test_upload(*context,qwen4_test_noise(rng,m*k,7.f));
    // Packed decode appends the gate to QKV. Exercise the same byte offset
    // with nonzero rows and compare against a standalone gate allocation.
    const size_t offset=m==24?8192*4:0;
    auto joined=dev(offset+z.size());
    test_ok(context->copy(joined.data<uint8_t>()+offset,z.mapped(),z.size()));
    const auto w=qwen4_test_upload(*context,qwen4_test_noise(rng,128,2.f));
    const auto step=qwen4_test_upload(*context,std::vector<uint32_t>{87,m,std::bit_cast<uint32_t>(1e-6f),0});
    const auto y=dev(m*k*4);
    const size_t size=size_t(m)*k/32*68;
    const auto want=dev(size),got=dev(size);
    auto a=test_value(ZeBatch::create(*context,2)),b=test_value(ZeBatch::create(*context,1));
    test_ok(a.add("gdn_out_sigmoid",gate.kernel,{(heads+15)/16,m,1},{128,1,1},{x,w,z,y,step,u(heads)}));
    test_ok(a.add("q16_pack",pack.kernel,{qwen4_pack_groups(m,k),1,1},{128,1,1},{y,y,want,step,u(m),u(k),u(5)}));
    test_ok(b.add("gdn_out_q16",fused.kernel,{(heads+15)/16,m,1},{128,1,1},{x,w,ZeArg(joined,offset),got,step,u(heads)}));
    test_ok(a.prepare());
    test_ok(b.prepare());
    test_ok(a.run());
    test_ok(b.run());
    std::vector<uint32_t> ref(size/4),result(size/4);
    test_ok(context->copy(ref.data(),want.mapped(),size));
    test_ok(context->copy(result.data(),got.mapped(),size));
    test_require(ref==result,"DeltaNet Q16 scales or activation bytes differ");
    // Prompts of 40 tokens and more take two tokens a thread: the same bytes.
    const std::vector<uint8_t> clear(size,0xcd);
    test_ok(context->copy(got.mapped(),clear.data(),size));
    auto c=test_value(ZeBatch::create(*context,1));
    test_ok(c.add("gdn_out_prefill",paired.kernel,{(heads+15)/16,m/2,1},{128,1,1},{x,w,ZeArg(joined,offset),got,step,u(heads)}));
    test_ok(c.prepare());
    test_ok(c.run());
    test_ok(context->copy(result.data(),got.mapped(),size));
    test_require(ref==result,"two tokens a thread: DeltaNet Q16 scales or activation bytes differ");
  }
}

#include "runner/kernel.hpp"
#include "runner/test_support.hpp"
#include "ze/batch.hpp"

#include <bit>
#include <cstring>

using namespace zero;
int main(int argc,char** argv) {
  test_require(argc==2,"usage: router_decode_test KERNEL_DIR");
  auto context=test_value(ZeContext::create());
  const auto original=test_value(Qwen4ZeKernel::load(*context,argv[1],"moe_router_block"));
  const auto fused=test_value(Qwen4ZeKernel::load(*context,argv[1],"moe_router_decode"));
  const auto prefill=test_value(Qwen4ZeKernel::load(*context,argv[1],"moe_router_batch"));
  const auto info=fused.kernel.info();
  test_require(info.subgroup_size==8 && info.registers==128 && !info.spill_bytes &&
               !info.private_bytes && !info.local_bytes,"unexpected decode router resources");
  constexpr uint32_t width=2048, experts=256;
  std::mt19937 rng(1701);
  const auto upload=[&](const auto& data) { return qwen4_test_upload(*context,data); };
  const auto weights=[&](size_t rows) {
    auto values=qwen4_test_noise(rng,width*rows,0.12f);
    std::vector<uint16_t> high(values.size());
    for (size_t i=0;i<values.size();++i) high[i]=uint16_t(std::bit_cast<uint32_t>(values[i])>>16);
    return upload(high);
  };
  const auto w=weights(experts), gate=weights(1);
  // The engine records the fused kernel for one token and for short pieces and MTP checks below 16 rows.
  for (const uint32_t m:{1u,2u,3u,5u,8u,9u,15u,16u}) {
    auto x=upload(qwen4_test_noise(rng,width*m,1.f));
    const std::vector<float> logits(m*experts+16,-774.f), scalar(m*16,-775.f);
    auto ref=upload(logits), ref_gate=upload(scalar), result=upload(logits), result_gate=upload(scalar);
    auto packed=upload(logits), packed_gate=upload(scalar);
    auto batch=test_value(ZeBatch::create(*context,2*m+3));
    const auto u=ZeArg::u32;
    for (uint32_t t=0;t<m;++t) {
      const ZeArg input(x,t*width*4);
      test_ok(batch.add("moe_router_block",original.kernel,{16,1,1},{128,1,1},
          {input,w,ZeArg(ref,t*experts*4),u(width),u(experts|0x80000000u)}));
      test_ok(batch.add("shared_gate",original.kernel,{1,1,1},{128,1,1},
          {input,gate,ZeArg(ref_gate,t*16*4),u(width),u(0x80000001u)}));
    }
    test_ok(batch.add("moe_router_decode",fused.kernel,{17,m,1},{128,1,1},{x,w,gate,result,result_gate}));
    if (m>1) {
      test_ok(batch.add("router prefill",prefill.kernel,{16,(m+7)/8,1},{128,1,1},
          {x,w,packed,u(m),u(width),u(experts|0x80000000u),u(experts)}));
      test_ok(batch.add("shared prefill",prefill.kernel,{1,(m+7)/8,1},{128,1,1},
          {x,gate,packed_gate,u(m),u(width),u(0x80000001u),u(16)}));
    }
    test_ok(batch.prepare());
    for (int pass=0;pass<6;++pass) {
      auto input=qwen4_test_noise(rng,m*width,1.f);
      if (pass<2) {
        // Exercise both halves of a tile boundary and the pipeline drain.
        input.assign(m*width,0.f);
        input[pass?width-1:127]=1.f;
        input[pass?width-128:128]=-0.5f;
      }
      std::memcpy(x.mapped(),input.data(),x.size());
      test_ok(batch.run());
      test_require(!std::memcmp(ref.mapped(),result.mapped(),ref.size()),"router logits differ");
      test_require(!std::memcmp(ref_gate.mapped(),result_gate.mapped(),ref_gate.size()),"shared gate differs");
      if (m>1) {
        test_require(!std::memcmp(packed.mapped(),result.mapped(),packed.size()),"router differs from prefill");
        test_require(!std::memcmp(packed_gate.mapped(),result_gate.mapped(),packed_gate.size()),"gate differs from prefill");
      }
    }
  }
}

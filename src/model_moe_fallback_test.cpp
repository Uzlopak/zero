#include "model_moe.hpp"
#include "model_moe_pack.hpp"
#include "non_moe_gpu.hpp"
#include "test_support.hpp"
#include <algorithm>
#include <array>
#include <cmath>
#include <cstring>
#include <string>
#include <vector>

namespace zero {
namespace {
constexpr uint32_t h=192, intermediate=192, capacity=64;
constexpr uint32_t raw_words=capacity*intermediate, packed_bytes=raw_words*10;

Buffer projection(VkDeviceContext& ctx, bool q8, bool gate) {
  const uint32_t rows=gate ? 2*intermediate : h, k=gate ? h : intermediate;
  const auto projection_rows=rows/(gate ? 2u : 1u);
  std::vector<uint8_t> raw(size_t(rows)*(k/64)*(q8 ? 68u : 36u));
  for (size_t i=0;i<raw.size();++i) raw[i]=uint8_t(i*37u+i/73u);
  if (q8) {
    for (size_t i=0;i<raw.size();i+=34) { raw[i]=0x10; raw[i+1]=0x21; }
  } else {
    for (size_t i=0;i<raw.size();i+=36)
      for (uint32_t j=0;j<4;++j) raw[i+j]=uint8_t(8u+(i/36+j)%24u);
  }
  auto result=test_value(kernel_buffer(ctx,raw.size()));
  if (q8) pack_xmx_q8(raw,result.data<uint8_t>(),projection_rows,k/64,1,gate);
  else pack_xmx_nvfp4(raw,result.data<uint8_t>(),projection_rows,k/64,1,gate);
  return result;
}

void check(VkDeviceContext& ctx, bool q8) {
  auto gate=projection(ctx,q8,true), down=projection(ctx,q8,false);
  auto input=test_value(kernel_buffer(ctx,capacity*h*4));
  auto packed_input=test_value(kernel_upload<uint32_t>(ctx,std::vector<uint32_t>(3*capacity*h/2,0u)));
  auto original=test_value(kernel_buffer(ctx,packed_bytes)), fused=test_value(kernel_buffer(ctx,packed_bytes));
  auto old_down=test_value(kernel_buffer(ctx,capacity*h*4)), new_down=test_value(kernel_buffer(ctx,capacity*h*4));
  auto routes=test_value(kernel_buffer(ctx,capacity*sizeof(ModelMoeRoute)));
  auto state=test_value(kernel_upload<uint32_t>(ctx,std::vector<uint32_t>(3*capacity,0u)));
  auto down_flags=test_value(kernel_upload<uint32_t>(ctx,std::vector<uint32_t>(3*capacity,1u)));
  auto jobs=test_value(kernel_buffer(ctx,14*4));
  auto fallback=test_value(kernel_buffer(ctx,(3+capacity)*4));
  auto step=test_value(kernel_upload<uint32_t>(ctx,std::array{0u,capacity,0u,0u}));
  auto scales=test_value(kernel_upload<float>(ctx,std::array{0.75f}));
  auto params=test_value(kernel_upload<float>(ctx,std::array{4.f,25.f,1.f}));
  const PipelineSpec direct{64,h,intermediate,1,uint32_t(INKLING_MOE_PACKED|INKLING_MOE_FALLBACK)|
      (q8 ? uint32_t(INKLING_MOE_Q8_FORMAT) : 0u)};
  const PipelineSpec xmx{8,h,intermediate,1,1};
  for (uint32_t i=0;i<capacity*h;++i)
    input.data<float>()[i]=float(int((i*37u+i/17u)%97u)-48)/127.f;
  // Force the precision fallback independently of the input packer's decision.
  // Both paths see identical FP32 rows, including a value below FP16 reconstruction.
  input.data<float>()[h-1]=std::ldexp(1.f,-80);
  for (uint32_t count : {1u,2u,3u,4u,5u,8u}) {
    for (uint32_t slot=0;slot<capacity;++slot) {
      routes.data<ModelMoeRoute>()[slot]={0,0.125f};
      state.data<uint32_t>()[slot]=1u;
      state.data<uint32_t>()[capacity+slot]=0u;
      state.data<uint32_t>()[2*capacity+slot]=slot;
      fallback.data<uint32_t>()[3+slot]=slot;
    }
    auto* words=jobs.data<uint32_t>();
    words[0]=1; words[1]=0; words[2]=count;
    for (uint32_t row=0;row<count;++row) words[3+row]=(row<<16u)|row;
    words[11]=uint32_t(count>4); words[12]=uint32_t(count>2 && count<=4); words[13]=0;
    const std::string prefix="inkling_moe_prefill"+std::to_string(count<=2 ? 2 : count<=4 ? 4 : 8);
    auto batch=test_value(KernelBatch::create(ctx));
    test_ok(batch.add("original gate","inkling_moe_gate_pack",direct,{intermediate/8,count,1},
        {{0,input},{1,gate},{6,original,true},{7,fallback},{8,params},{9,routes},
         {10,scales},{11,step},{13,state,true}}));
    test_ok(batch.add("inline gate",prefix+(q8 ? "_gate_q8_pack" : "_gate_pack"),xmx,{intermediate/32,1,1},
        {{0,packed_input},{1,gate},{6,fused,true},{7,jobs},{8,params},{10,scales},{11,state,true},{12,input}}));
    test_ok(batch.add("original down","inkling_moe_down",direct,{h/8,count,1},
        {{1,down},{5,old_down,true},{6,original},{7,fallback},{9,routes},{10,step},{11,scales}}));
    test_ok(batch.add("inline down",prefix+(q8 ? "_down_q8_pack" : "_down_pack"),xmx,{h/64,1,1},
        {{1,down},{5,new_down,true},{6,fused},{7,jobs},{9,routes},{10,down_flags},{11,scales}}));
    for (uint32_t replay : {0u,1u}) {
      input.data<float>()[1]=float(replay+1u)/7.f;
      test_ok(batch.run());
      test_require(std::memcmp(original.mapped(),fused.mapped(),count*intermediate*4)==0,
          "inline Gate/Up fallback changed SIMD16 arithmetic");
      test_require(std::memcmp(old_down.mapped(),new_down.mapped(),count*h*4)==0,
          "inline Down fallback changed SIMD16 arithmetic");
    }
  }
}
}
}

int main() {
  auto ctx=zero::test_value(zero::VkDeviceContext::create(false));
  zero::check(ctx,false);
  zero::check(ctx,true);
}

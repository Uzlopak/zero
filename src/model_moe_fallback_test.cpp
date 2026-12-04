#include "model_moe.hpp"
#include "model_moe_pack.hpp"
#include "non_moe_gpu.hpp"
#include "test_support.hpp"
#include <algorithm>
#include <array>
#include <bit>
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

void check_prefill_weights(VkDeviceContext& ctx) {
  constexpr uint32_t width=64, jobs=8;
  constexpr std::array<float,8> magnitudes{0.f,0.5f,1.f,1.5f,2.f,3.f,4.f,6.f};
  // Give every possible scale byte all sixteen E2M1 nibbles. Selecting
  // one K column per route exposes each decoded weight directly at the output.
  std::array<uint8_t,width*36> raw{};
  for (uint32_t row=0; row<width; ++row) {
    for (uint32_t panel=0; panel<4; ++panel) {
      raw[row*36+panel]=uint8_t(row*4+panel);
      for (uint32_t i=0; i<8; ++i)
        raw[row*36+4+panel*8+i]=uint8_t(i | ((i+8)<<4));
    }
  }
  auto weights=test_value(kernel_buffer(ctx,raw.size()));
  pack_xmx_nvfp4(raw,weights.data<uint8_t>(),width,1,1,false);
  std::vector<uint16_t> handoff(width*width*3);
  for (uint32_t k=0; k<width; ++k)
    handoff[k*width+k]=0x3c00;
  auto input=test_value(kernel_upload<uint16_t>(ctx,handoff));
  auto output=test_value(kernel_upload<float>(ctx,std::vector<float>(width*width,1234.f)));
  auto routes=test_value(kernel_upload<ModelMoeRoute>(ctx,std::vector<ModelMoeRoute>(width,{0,1.f})));
  auto flags=test_value(kernel_upload<uint32_t>(ctx,std::vector<uint32_t>(2*width,0)));
  auto scale=test_value(kernel_upload<float>(ctx,std::array{1.f}));
  std::vector<uint32_t> list(1+jobs*10+2+jobs);
  list[0]=jobs;
  list[1+jobs*10]=jobs;
  for (uint32_t j=0; j<jobs; ++j) {
    list[2+j*10]=8;
    for (uint32_t i=0; i<8; ++i) list[3+j*10+i]=j*8+i;
    list[3+jobs*10+j]=j;
  }
  auto compact=test_value(kernel_upload<uint32_t>(ctx,list));
  auto batch=test_value(KernelBatch::create(ctx));
  test_ok(batch.add("prefill NVFP4 one-hot projection","inkling_moe_prefill8_down_pack",
      {8,width,width,1,1u|(width<<INKLING_MOE_PREFILL_ROWS_SHIFT)},{1,jobs,1},
      {{1,weights},{5,output,true},{6,input},{7,compact},{9,routes},{10,flags},{11,scale}}));
  test_ok(batch.run());
  for (uint32_t row=0; row<width; ++row) for (uint32_t k=0; k<width; ++k) {
    const uint32_t encoded=row*4+k/16, exponent=(encoded/8)%16, mantissa=encoded%8;
    const float multiplier=encoded==0x7f ? 0.f : exponent==0 ? std::ldexp(float(mantissa),-9)
        : std::ldexp(1.f+float(mantissa)/8.f,int(exponent)-7);
    const float expected=multiplier*magnitudes[k%8]*(k%16<8 ? 1.f : -1.f);
    test_require(output.data<float>()[k*width+row]==expected,"prefill NVFP4 scale or nibble mismatch");
  }
}

float unpack_handoff(const uint16_t* components,size_t plane,size_t index) {
  const uint32_t high=components[index], mid=components[plane+index], low=components[2*plane+index];
  if (high<32u && (mid&0xe000u)==0x4000u)
    return std::bit_cast<float>((high<<27u)|((mid&0x1fffu)<<14u)|low);
  const auto half=[](uint32_t bits) {
    const auto exponent=(bits>>10u)&31u,mantissa=bits&1023u;
    const auto x=exponent ? std::ldexp(1.0+double(mantissa)/1024.0,int(exponent)-15)
                          : std::ldexp(double(mantissa),-24);
    return bits&0x8000u ? -x : x;
  };
  if ((mid&0x7fffu)==0u && (low&0x7fffu)==0u) return float(half(high));
  return float(half(high)+std::ldexp(half(mid),-12)+std::ldexp(half(low),-24));
}

void check(VkDeviceContext& ctx, bool q8) {
  auto gate=projection(ctx,q8,true), down=projection(ctx,q8,false);
  auto input=test_value(kernel_buffer(ctx,capacity*h*4));
  auto packed_input=test_value(kernel_upload<uint32_t>(ctx,std::vector<uint32_t>(3*capacity*h/2,0u)));
  auto original=test_value(kernel_buffer(ctx,packed_bytes));
  auto fused=test_value(kernel_buffer(ctx,3*raw_words*sizeof(uint16_t)));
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
      // Tiny SwiGLU bounds keep nonzero inputs in tanh's saturated range
      // while producing finite FP32 outputs below all three FP16 planes.
      params.data<float>()[0]=replay ? std::ldexp(1.f,-33) : 4.f;
      params.data<float>()[1]=replay ? std::ldexp(1.f,-33) : 25.f;
      input.data<float>()[1]=float(replay+1u)/7.f;
      test_ok(batch.run());
      for (uint32_t index=0; index<count*intermediate; ++index) {
        const float actual=unpack_handoff(fused.data<uint16_t>(),raw_words,index);
        const float expected=original.data<float>()[index];
        // Both producers use native SIMD8. Check the packed escape path bit
        // for bit, including values too small for all three FP16 planes.
        if (std::bit_cast<uint32_t>(actual)!=std::bit_cast<uint32_t>(expected)) {
          std::cerr << "handoff q8=" << q8 << " count=" << count << " replay=" << replay
                    << " index=" << index << " actual=" << actual << " expected=" << expected << '\n';
          test_require(false,"packed handoff lost FP32 Gate/Up value");
        }
      }
      if (replay)
        test_require(state.data<uint32_t>()[capacity]!=0,"tiny Gate values did not trigger Down repair");
      for (uint32_t index=0;index<count*h;++index)
        test_require(test_fp32_close(old_down.data<float>()[index],new_down.data<float>()[index]),
            "inline native SIMD8 Down fallback lost accuracy");
    }
  }
}
}
}

int main() {
  auto ctx=zero::test_value(zero::VkDeviceContext::create(false));
  zero::check_prefill_weights(ctx);
  zero::check(ctx,false);
  zero::check(ctx,true);
}

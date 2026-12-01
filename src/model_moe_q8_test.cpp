#include "model_moe.hpp"
#include "model_moe_pack.hpp"
#include "non_moe_gpu.hpp"
#include "test_support.hpp"
#include <cstring>

namespace zero {
namespace {
struct Weights { Buffer rows, tiles; };
Weights weights(VkDeviceContext& ctx, uint32_t n, uint32_t k, bool gate) {
  constexpr uint32_t experts=2;
  const uint32_t rows=gate ? 2*n : n;
  std::vector<uint8_t> raw(size_t(experts)*rows*(k/64)*68);
  const std::array<uint16_t,4> scales{0x2110,0x9800,0x1a00,0};
  for (size_t b=0;b<raw.size()/34;++b) {
    const uint16_t scale=scales[b%scales.size()];
    std::memcpy(raw.data()+b*34,&scale,2);
    for (uint32_t i=0;i<32;++i) raw[b*34+2+i]=uint8_t(b*53+i*37);
  }
  auto row_buffer=test_value(kernel_buffer(ctx,raw.size()));
  auto tile_buffer=test_value(kernel_buffer(ctx,raw.size()));
  for (size_t i=0;i<raw.size();i+=68) {
    auto* out=row_buffer.data<uint8_t>()+i;
    const auto* in=raw.data()+i;
    std::memcpy(out,in,2); std::memcpy(out+2,in+34,2);
    std::memcpy(out+4,in+2,32); std::memcpy(out+36,in+36,32);
  }
  pack_xmx_q8(raw,tile_buffer.data<uint8_t>(),n,k/64,experts,gate);
  return {std::move(row_buffer),std::move(tile_buffer)};
}
}
}
int main() {
  using namespace zero;
  constexpr uint32_t h=192, intermediate=192, top=2;
  auto ctx=test_value(VkDeviceContext::create(false));
  auto gate=weights(ctx,intermediate,h,true), down=weights(ctx,h,intermediate,false);
  auto x=test_value(kernel_buffer(ctx,h*4));
  auto params=test_value(kernel_upload<float>(ctx,std::array{4.f,25.f,1.f}));
  auto scales=test_value(kernel_upload<float>(ctx,std::array{0.75f,-1.25f}));
  auto routes=test_value(kernel_upload<ModelMoeRoute>(ctx,std::array{ModelMoeRoute{0,0.4f},ModelMoeRoute{1,0.6f}}));
  auto step=test_value(kernel_upload<uint32_t>(ctx,std::array{0u,1u,0u,0u}));
  auto raw_gate=test_value(kernel_buffer(ctx,top*intermediate*4)), tiled_gate=test_value(kernel_buffer(ctx,top*intermediate*4));
  auto virtual_gate=test_value(kernel_buffer(ctx,top*intermediate*4));
  auto raw_down=test_value(kernel_buffer(ctx,top*h*4)), tiled_down=test_value(kernel_buffer(ctx,top*h*4));
  auto batch=test_value(KernelBatch::create(ctx));
  for (bool tiled : {false,true}) {
    const PipelineSpec spec{1,h,intermediate,2,uint32_t(INKLING_MOE_Q8_FORMAT)|(tiled?uint32_t(INKLING_MOE_PACKED):0u)};
    const auto& handoff=tiled?tiled_gate:raw_gate;
    test_ok(batch.add(tiled?"tiled gate":"row gate","inkling_moe_gate",spec,{intermediate/8,top,1},
        {{0,x},{1,tiled?gate.tiles:gate.rows},{6,handoff,true},{8,params},{9,routes},{10,scales},{11,step}}));
    test_ok(batch.add(tiled?"tiled down":"row down","inkling_moe_down",spec,{h/8,top,1},
        {{1,tiled?down.tiles:down.rows},{5,tiled?tiled_down:raw_down,true},{6,handoff},
         {9,routes},{10,step},{11,scales}}));
  }
  const PipelineSpec virtual_spec{1,h,intermediate,2,uint32_t(INKLING_MOE_Q8_FORMAT)|INKLING_MOE_PACKED};
  test_ok(batch.add("virtual SIMD16 gate","inkling_moe_gate_virtual16",virtual_spec,{intermediate/8,top,1},
      {{0,x},{1,gate.tiles},{6,virtual_gate,true},{8,params},{9,routes},{10,scales},{11,step}}));
  test_ok(batch.prepare());
  for (uint32_t pattern : {0u,1u}) {
    for (uint32_t i=0;i<h;++i) x.data<float>()[i]=float(int((i*37+pattern*11)%97)-48)/127.f;
    test_ok(batch.run());
    test_require(std::memcmp(raw_gate.mapped(),tiled_gate.mapped(),raw_gate.size())==0,
                 "lossless Q8 storage changed exact SIMD16 Gate/Up arithmetic");
    test_require(std::memcmp(raw_gate.mapped(),virtual_gate.mapped(),raw_gate.size())==0,
                 "physical SIMD8 changed the virtual SIMD16 Gate/Up tree");
    test_require(std::memcmp(raw_down.mapped(),tiled_down.mapped(),raw_down.size())==0,
                 "lossless Q8 storage changed exact SIMD16 Down arithmetic");
  }
}

#include "model_moe.hpp"
#include "non_moe_gpu.hpp"
#include "xmx_decode_reference_test.hpp"
#include "test_support.hpp"
#include <algorithm>
#include <array>
#include <iostream>
#include <vector>

int main() {
  using namespace zero;
  auto ctx=test_value(VkDeviceContext::create());
  if (!ctx.xmx_moe_supported() || !ctx.xmx_anv_accumulator_layout()) return 77;
  constexpr uint32_t h=2304,n=1152,e=128,top=8,guard=16;
  std::vector<float> input(h),bias(e),logits(e);
  for (uint32_t i=0;i<e;++i) {
    logits[i]=float(int((i*37)%113)-56)/17.f;
    bias[i]=float(int(i%13)-6)/32.f;
  }
  auto x=test_value(kernel_upload<float>(ctx,input));
  auto b=test_value(kernel_upload<float>(ctx,bias));
  auto l=test_value(kernel_upload<float>(ctx,logits));
  auto p=test_value(kernel_upload<float>(ctx,std::array{0.7f,1.25f,1.f}));
  auto active=test_value(kernel_upload<uint32_t>(ctx,std::array{0u,1u,0u,0u}));
  auto error=test_value(kernel_upload<uint32_t>(ctx,std::array{0u}));
  auto a=test_value(kernel_buffer(ctx,top*sizeof(ModelMoeRoute)));
  auto r=test_value(kernel_buffer(ctx,top*sizeof(ModelMoeRoute)));
  auto planes=test_value(kernel_upload<uint16_t>(ctx,std::vector<uint16_t>(3*h+guard,0xdead)));
  auto flags=test_value(kernel_upload<uint32_t>(ctx,std::vector<uint32_t>(4+guard,0xdeadbeef)));
  auto batch=test_value(KernelBatch::create(ctx));
  const PipelineSpec spec{1,h,n,e,1};
  test_ok(batch.add("route reference","inkling_route_top8",spec,{1,1,1},
      {{0,error,true},{1,b},{7,l},{8,p},{9,a,true},{10,active}}));
  test_ok(batch.add("route and activation pack","inkling_route_top8_pack",spec,{1,1,1},
      {{0,error,true},{1,b},{6,x},{7,l},{8,p},{9,r,true},{10,active},
       {11,planes,true},{12,flags,true}}));
  test_ok(batch.prepare());
  const auto* graph=test_value(batch.recorded_graph());
  test_require(graph->dispatches[1].subgroup==8 &&
      graph->dispatches[1].workgroup==std::array{128u,1u,1u},"route-pack lane ABI changed");
  for (uint32_t replay=0;replay<4;++replay) {
    for (uint32_t i=0;i<h;++i) input[i]=float(int((i*19)%61)-30)/127.f;
    if (replay==1) std::fill(input.begin(),input.end(),0.f);
    if (replay==2) input[253]=0x1p-80f;
    std::ranges::copy(input,x.data<float>());
    std::fill_n(flags.data<uint32_t>(),4,UINT32_MAX);
    test_ok(batch.run());
    const uint32_t bad=replay==2?1u:0u;
    test_require(flags.data<uint32_t>()[0]==bad,"route-pack retained a stale validity flag");
    test_require(flags.data<uint32_t>()[1]==(bad?n/8:0u) &&
        flags.data<uint32_t>()[2]==top && flags.data<uint32_t>()[3]==1u,
        "route-pack did not publish fresh fallback arguments");
    for (uint32_t slot=0;slot<top;++slot) {
      const auto lhs=a.data<ModelMoeRoute>()[slot],rhs=r.data<ModelMoeRoute>()[slot];
      test_require(lhs.expert==rhs.expert && lhs.weight==rhs.weight,
          "packing changed route order, IDs or weights");
    }
    if (!bad) {
      std::vector<uint16_t> ordered(3*h);
      for (uint32_t c=0;c<h;++c) for (uint32_t part=0;part<3;++part)
        ordered[part*h+c]=planes.data<uint16_t>()[(3*(c/2)+part)*2+(c&1)];
      xmx_screen_test::check_planes(ordered,input);
    }
    for (uint32_t i=0;i<guard;++i)
      test_require(planes.data<uint16_t>()[3*h+i]==0xdead &&
          flags.data<uint32_t>()[4+i]==0xdeadbeef,"route-pack overwrote output guards");
  }
  const auto& d=batch.measurements()[1].diagnostics;
  test_require(d.register_spill_stats && d.registers && d.registers<=64 &&
      !d.spills && !d.fills,"route-pack exceeded its register budget or spilled");
  test_ok(ctx.validation_status());
  std::cout<<"route_pack_replays=4 grf="<<d.registers<<" slm="<<d.slm_bytes<<" spills=0 fills=0\n";
}

#include "model_moe.hpp"
#include "non_moe_gpu.hpp"
#include "xmx_decode_bench_fixture.hpp"
#include "xmx_decode_screen.hpp"
#include "test_support.hpp"
#include <algorithm>
#include <array>
#include <cstdlib>
#include <iostream>

int main(int argc,char** argv) {
  using namespace zero;
  const bool route_pack=argc==2 && std::string_view(argv[1])=="--route-pack";
  const bool wide=route_pack || (argc==2 && std::string_view(argv[1])=="--sparse");
  test_require(argc==1 || wide,"usage: model_moe_xmx_decode_test [--route-pack|--sparse]");
  test_require(unsetenv("ZERO_MOE_DECODE_XMX_ROUTE_PACK")==0,"clear route-pack setting");
  auto ctx=test_value(VkDeviceContext::create());
  if (!ctx.xmx_moe_supported() || !ctx.xmx_anv_accumulator_layout()) return 77;
  auto fixture=test_value(XmxBenchFixture::create(ctx,false));
  constexpr uint32_t h=2304,n=1152,guard=16;
  const uint32_t e=wide?128u:8u;
  if (wide) {
    const size_t bank=fixture->raw.size();
    fixture->raw.resize(bank*(e/8u));
    for (uint32_t copy=1;copy<e/8u;++copy)
      std::copy_n(fixture->raw.begin(),bank,fixture->raw.begin()+ptrdiff_t(copy*bank));
  }
  std::vector<uint8_t> down(size_t(e)*h*(n/64)*36);
  for (uint32_t expert=0;expert<e;++expert) for (uint32_t row=0;row<h;++row) {
    const uint32_t k=row%n,within=k%64,group=within/16;
    const size_t block=(size_t(expert)*h+row)*(n/64)+k/64;
    down[block*36+group]=0x38;
    down[block*36+4+group*8+(within&7)]=uint8_t(2u<<((within&8)?4u:0u));
  }
  const std::vector<float> ones(e,1.f),router(size_t(e)*h,0.f);
  const ModelMoeSpec spec{h,n,e,8,0.7f,1.25f,1.f};
  auto weights=test_value(ModelMoeWeights::create(ctx,spec,
      {fixture->raw,down,router,ones,ones,ones}));
  auto output_a=test_value(kernel_upload<float>(ctx,std::vector<float>(h+guard,1234.f)));
  auto output_b=test_value(kernel_upload<float>(ctx,std::vector<float>(h+guard,1234.f)));
  test_require(unsetenv("ZERO_MOE_DECODE_XMX")==0,"clear XMX option");
  auto scalar_scratch=test_value(ModelMoeScratch::create(ctx,spec));
  auto scalar=test_value(KernelBatch::create(ctx));
  test_ok(weights.record(scalar,fixture->buffers[0],output_a,scalar_scratch));
  test_ok(scalar.prepare());
  test_require(setenv("ZERO_MOE_DECODE_XMX",wide?"16":"2",1)==0,"select XMX decode");
  test_require(setenv("ZERO_MOE_DECODE_XMX_WG",wide?"128":"64",1)==0,"select XMX workgroup");
  if (route_pack) test_require(setenv("ZERO_MOE_DECODE_XMX_ROUTE_PACK","1",1)==0,"select experimental route-pack");
  auto xmx_scratch=test_value(ModelMoeScratch::create(ctx,spec));
  auto xmx=test_value(KernelBatch::create(ctx));
  test_ok(weights.record(xmx,fixture->buffers[0],output_b,xmx_scratch));
  test_ok(xmx.prepare());
  const auto* graph=test_value(xmx.recorded_graph());
  const auto candidate=std::ranges::find(graph->dispatches,"inkling_moe_m1_xmx",&RecordedDispatch::shader);
  test_require(candidate!=graph->dispatches.end(),"production M1 graph did not select the XMX candidate");
  test_require(candidate->grid==std::array{wide?288u:72u,8u,1u} &&
      candidate->workgroup==std::array{wide?128u:64u,1u,1u},
      "production split2 workgroup64 launch mismatch");
  if (route_pack) {
    test_require(std::ranges::count(graph->dispatches,"inkling_route_top8_pack",&RecordedDispatch::shader)==1 &&
        std::ranges::count(graph->dispatches,"inkling_moe_m1_pack",&RecordedDispatch::shader)==0,
        "production graph did not fuse activation packing into route selection");
  } else {
    test_require(std::ranges::count(graph->dispatches,"inkling_route_top8_pack",&RecordedDispatch::shader)==0 &&
        std::ranges::count(graph->dispatches,"inkling_moe_m1_pack",&RecordedDispatch::shader)==1,
        "default XMX graph selected the slower experimental route-pack path");
  }
  for (uint32_t replay=0;replay<3;++replay) {
    auto* input=fixture->buffers[0].data<float>();
    if (replay==1) {std::fill_n(input,h,0.f);input[253]=0x1p-80f;}
    if (replay==2) std::ranges::copy(fixture->host_input,input);
    test_ok(scalar.run());test_ok(xmx.run());
    const auto error=test_value(compare_xmx_decode({output_a.data<float>(),h},{output_b.data<float>(),h}));
    test_require(error.acceptable(),"integrated XMX MoE output exceeds 2e-5");
    const auto a=scalar_scratch.routes(),b=xmx_scratch.routes();
    for (size_t slot=0;slot<a.size();++slot)
      test_require(a[slot].expert==b[slot].expert && a[slot].weight==b[slot].weight,
          "XMX selection changed routing before the Gate/Up producer");
    for (uint32_t i=h;i<h+guard;++i)
      test_require(output_a.data<float>()[i]==1234 && output_b.data<float>()[i]==1234,"MoE output guard changed");
    std::cout<<"production_replay="<<replay<<" max_abs="<<error.max_abs_error<<'\n';
  }
  test_require(setenv("ZERO_MOE_DECODE_XMX_WG","48",1)==0,"select invalid workgroup");
  const auto invalid=ModelMoeScratch::create(ctx,spec);
  test_require(!invalid,"unsupported production workgroup must return a checked error");
  test_require(setenv("ZERO_MOE_DECODE_XMX_WG","128",1)==0 &&
      setenv("ZERO_MOE_DECODE_XMX_ROUTE_PACK","2",1)==0,"select invalid route-pack setting");
  test_require(!ModelMoeScratch::create(ctx,spec),"invalid route-pack mode was accepted");
  test_require(setenv("ZERO_MOE_DECODE_XMX_ROUTE_PACK","0",1)==0 &&
      setenv("ZERO_MOE_DECODE_XMX","16",1)==0 &&
      setenv("ZERO_MOE_DECODE_XMX_WG","64",1)==0,"select incomplete K chains");
  test_require(!ModelMoeScratch::create(ctx,spec),"workgroup with incomplete K chains was accepted");
  test_require(unsetenv("ZERO_MOE_DECODE_XMX")==0,"clear XMX option");
  test_require(unsetenv("ZERO_MOE_DECODE_XMX_WG")==0,"clear XMX workgroup option");
  test_require(unsetenv("ZERO_MOE_DECODE_XMX_ROUTE_PACK")==0,"clear route-pack option");
}

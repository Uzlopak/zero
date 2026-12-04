#include "xmx_decode_record.hpp"
#include "xmx_decode_weights.hpp"
#include "xmx_decode_screen.hpp"
#include "xmx_decode_reference_test.hpp"
#include "model_moe.hpp"
#include "model_moe_pack.hpp"
#include "specialization_ids.hpp"
#include "test_support.hpp"
#include <algorithm>
#include <array>
#include <bit>
#include <cmath>
#include <iostream>
#include <vector>

namespace {
constexpr uint32_t h=2304, n=1152, top=8, guard=16;
constexpr size_t outputs=size_t(top)*n;
std::vector<uint8_t> weights(uint32_t experts) {
  std::vector<uint8_t> raw(size_t(experts)*2*n*(h/64)*36);
  for (size_t block=0;block<raw.size()/36;++block) {
    for (size_t group=0;group<4;++group)
      raw[block*36+group]=uint8_t(16+(block*3+group*7)%33);
    for (size_t i=0;i<32;++i)
      raw[block*36+4+i]=uint8_t(((block*3+i*5)&15)|(((block*7+i*3)&15)<<4));
  }
  return raw;
}
}

int main(int argc,char** argv) {
  using namespace zero;
  test_require(argc<=5,"usage: xmx_decode_gpu_test [K_SPLITS [WORKGROUP [TILES [global]]]]");
  const uint32_t splits=argc>=2?test_value(parse_number<uint32_t>(argv[1],"K_SPLITS")):1u;
  const uint32_t wg=argc>=3?test_value(parse_number<uint32_t>(argv[2],"WORKGROUP")):32u;
  const uint32_t tiles=argc>=4?test_value(parse_number<uint32_t>(argv[3],"TILES")):1u;
  const bool global=argc==5 && std::string_view(argv[4])=="global";
  const bool device_local=argc==5 && std::string_view(argv[4])=="sparse-local";
  const bool sparse=device_local || (argc==5 && std::string_view(argv[4])=="sparse");
  test_require(argc<5 || global || sparse,"unknown test mode");
  const uint32_t experts=sparse?128u:8u;
  test_require(splits==1 || splits==2 || splits==4 || splits==8 || splits==16 || splits==32,
      "K_SPLITS must be 1, 2, 4, 8, 16 or 32");
  auto ctx=test_value(VkDeviceContext::create());
  if (!ctx.xmx_moe_supported() || !ctx.xmx_anv_accumulator_layout()) {
    std::cout<<"SKIP Arc 140T ANV FP16 fragment mapping unavailable\n";
    return 77;
  }
  auto raw=weights(experts);
  auto w=test_value(upload_xmx_decode_weights(ctx,raw,experts,device_local));
  std::vector<float> input(h),canary(outputs+guard,1234.0f);
  std::array<ModelMoeRoute,top> routes{};
  for (uint32_t i=0;i<top;++i) routes[i]={(i*(sparse?17u:3u)+7)%experts,float(i+1)/36};
  const std::array<float,8> scale_pattern{1,0.5f,1.25f,0.25f,0.75f,1.5f,0.125f,1};
  std::vector<float> scale(experts);
  for (uint32_t i=0;i<experts;++i) scale[i]=scale_pattern[i%8];
  auto x=test_value(kernel_upload<float>(ctx,input));
  auto r=test_value(kernel_upload<ModelMoeRoute>(ctx,routes));
  auto s=test_value(kernel_upload<float>(ctx,scale));
  auto p=test_value(kernel_upload<float>(ctx,std::array{0.7f,1.25f,1.0f}));
  auto step=test_value(kernel_upload<uint32_t>(ctx,std::array{0u,1u,0u,0u}));
  auto planes=test_value(kernel_buffer(ctx,3*h*sizeof(uint16_t)));
  auto flag=test_value(Buffer::create(ctx,4*sizeof(uint32_t),
      VK_BUFFER_USAGE_STORAGE_BUFFER_BIT|VK_BUFFER_USAGE_INDIRECT_BUFFER_BIT));
  auto candidate=test_value(kernel_upload<float>(ctx,canary));
  auto control=test_value(kernel_upload<float>(ctx,canary));
  auto batch=test_value(KernelBatch::create(ctx));
  auto short_planes=test_value(kernel_buffer(ctx,4));
  test_require(!record_xmx_decode_candidate(batch,experts,
      {x,w,p,r,s,step,short_planes,flag,candidate}),"short activation planes must fail before recording");
  test_require(!record_xmx_decode_candidate(batch,0,
      {x,w,p,r,s,step,planes,flag,candidate}),"empty expert bank must fail before recording");
  test_require(!record_xmx_decode_candidate(batch,experts,
      {x,w,p,r,s,step,planes,flag,candidate},splits,false,40),"unsupported workgroup must fail before recording");
  test_require(!record_xmx_decode_candidate(batch,experts,
      {x,w,p,r,s,step,planes,flag,candidate},splits,false,wg,3),"unsupported tile count must fail before recording");
  r.data<ModelMoeRoute>()[0].expert=experts;
  auto invalid_routes=test_value(KernelBatch::create(ctx));
  test_require(!record_xmx_decode_candidate(invalid_routes,experts,
      {x,w,p,r,s,step,planes,flag,candidate}),"out-of-bank route must fail before recording");
  std::ranges::copy(routes,r.data<ModelMoeRoute>());
  Buffer partials;
  const size_t partial_values=size_t(splits)*top*n*2u;
  if (global) {
    test_require(tiles==1,"global mode has one output tile");
    partials=test_value(kernel_upload<float>(ctx,std::vector<float>(partial_values+guard,1234.f)));
    auto invalid=test_value(KernelBatch::create(ctx));
    test_require(!record_xmx_decode_global(invalid,experts,
        {x,w,p,r,s,step,planes,flag,candidate},short_planes,splits,wg),"short partials must fail before recording");
    test_ok(record_xmx_decode_global(batch,experts,{x,w,p,r,s,step,planes,flag,candidate},partials,splits,wg));
  } else test_ok(record_xmx_decode_candidate(batch,experts,{x,w,p,r,s,step,planes,flag,candidate},splits,false,wg,tiles));
  test_ok(batch.add("M1 vector control","inkling_moe_gate_decode",
      {1,h,n,experts,INKLING_MOE_PACKED,true,16},{n/8,top,1},
      {{0,x},{1,w},{6,control,true},{8,p},{9,r},{10,s}}));
  test_ok(batch.prepare());
  const auto* graph=test_value(batch.recorded_graph());
  test_require(graph->dispatches.size()==(global?5u:4u),"screen dispatch count does not match reduction mode");
  test_require(graph->dispatches[0].shader=="inkling_moe_m1_pack",
      "M1 packing must select the interleaved producer");
  const auto& fallback=graph->dispatches[global?3:2];
  test_require(fallback.indirect_buffer!=0 && fallback.indirect_offset==sizeof(uint32_t),
      "packing must drive fallback indirectly after its validity word");
  const auto grid=global?std::array{(n/4u*splits)/(wg/8u),8u,1u}:
      std::array{n/(4u*(wg/8u/splits)*tiles),8u,1u};
  test_require(graph->dispatches[1].grid==grid &&
      graph->dispatches[1].subgroup==8,"candidate must use its own M1 geometry");
  test_require(graph->dispatches[1].workgroup==std::array{wg,1u,1u},"candidate workgroup selection mismatch");
  for (const auto& measurement:batch.measurements()) if (measurement.name=="M1 XMX gate and up") {
    const auto& d=measurement.diagnostics;
    std::cout<<"candidate_resources grf="<<d.registers<<" slm="<<d.slm_bytes
        <<" spills="<<d.spills<<" fills="<<d.fills<<" subgroup="<<d.subgroup_size<<'\n';
    test_require(d.register_spill_stats && d.workgroup_memory_stats && d.registers &&
        d.registers<=64 && d.slm_bytes<=wg*4u*tiles && !d.spills && !d.fills,
        "XMX variant exceeds its resource ceiling or spills");
  }
  bool qualified=true;
  for (uint32_t replay=0;replay<7;++replay) {
    std::fill(input.begin(),input.end(),0.0f);
    if (replay==1) input[17]=0.125f;
    if (replay==2) for (uint32_t i=0;i<h;++i) input[i]=float(int((i*19)%61)-30)/127.0f;
    if (replay==3) input[253]=std::ldexp(1.0f,-80);
    if (replay==4) input[17]=std::ldexp(1.0f,-40);
    if (replay==5) input[h-1]=0.25f;
    if (replay==6) for (uint32_t i=0;i<h;++i) input[i]=8.f*float(int((i*19)%61)-30)/127.f;
    std::ranges::copy(input,x.data<float>());
    std::ranges::copy(canary,candidate.data<float>());
    std::ranges::copy(canary,control.data<float>());
    if (global) std::fill_n(partials.data<float>(),partial_values+guard,1234.f);
    // Alternate deliberately stale flags; the packer must overwrite them.
    flag.data<uint32_t>()[0]=replay%2==0?1u:0u;
    std::fill_n(flag.data<uint32_t>()+1,3,UINT32_MAX);
    test_ok(batch.run());
    test_require(flag.data<uint32_t>()[0]==uint32_t(replay==3),"packer retained a stale flag");
    test_require(flag.data<uint32_t>()[1]==(replay==3?n/8:0u) &&
        flag.data<uint32_t>()[2]==top && flag.data<uint32_t>()[3]==1u,
        "packer retained stale indirect arguments");
    if (replay!=3) {
      // Reconstruct the independent oracle's three-plane view from twelve-byte
      // records. channel/2 selects the word; channel&1 selects its FP16 half.
      std::vector<uint16_t> ordered(3*h);
      for (uint32_t channel=0;channel<h;++channel) for (uint32_t part=0;part<3;++part)
        ordered[part*h+channel]=planes.data<uint16_t>()[(3u*(channel/2u)+part)*2u+(channel&1u)];
      xmx_screen_test::check_planes(ordered,input);
    }
    for (size_t i=outputs;i<outputs+guard;++i)
      test_require(candidate.data<float>()[i]==1234 && control.data<float>()[i]==1234,
          "Gate/Up wrote beyond its complete handoff");
    if (global) for (size_t i=partial_values;i<partial_values+guard;++i)
      test_require(partials.data<float>()[i]==1234.f,"global producer overwrote partial guards");
    const auto comparison=test_value(compare_xmx_decode({control.data<float>(),outputs},
                                                       {candidate.data<float>(),outputs}));
    xmx_screen_test::check_reference(raw,input,routes,scale,{candidate.data<float>(),outputs});
    xmx_screen_test::check_reference(raw,input,routes,scale,{control.data<float>(),outputs});
    test_require(!comparison.nonfinite_values,"screen produced nonfinite handoff values");
    qualified=qualified && comparison.acceptable();
    test_require(comparison.acceptable(),"Gate/Up exceeds the fixed numerical tolerance");
    // Bit differences remain diagnostic; finite error <=2e-5 qualifies numerically.
    std::cout<<"screen_case="<<replay<<" values="<<comparison.values
        <<" differing="<<comparison.differing_values<<" max_abs="<<comparison.max_abs_error
        <<" exact="<<comparison.exact()<<'\n';
  }
  std::cout<<"numerical_candidate_qualified="<<qualified<<" performance_allowed="<<qualified<<'\n';
  test_ok(ctx.validation_status());
}

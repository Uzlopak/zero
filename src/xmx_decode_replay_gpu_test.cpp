#include "xmx_decode_bench_fixture.hpp"
#include "xmx_decode_replay.hpp"
#include "xmx_decode_screen.hpp"
#include "xmx_decode_reference_test.hpp"
#include <cstdlib>
#include <unistd.h>

int main() {
  using namespace zero;
  const char* configured=std::getenv("ZERO_MODEL");
  const std::string path=configured?configured:"/home/aras/models/Inkling-2-Mini-UD-Q4_K_XL.gguf";
  if (access(path.c_str(),R_OK)!=0) return 77;
  auto file=test_value(GgufFile::open(path));
  auto real=test_value(xmx_decode_real_weights(file,0));
  auto ctx=test_value(VkDeviceContext::create(false));
  if (!ctx.xmx_moe_supported() || !ctx.xmx_anv_accumulator_layout()) return 77;
  ModelMoeCapture capture{128,200,0,0,17,std::vector<float>(2304),{},xmx_decode_weight_identity(real)};
  for (uint32_t i=0;i<2304;++i) capture.input[i]=float(int((i*7)%41)-20)/127.f;
  for (uint32_t i=0;i<8;++i) capture.routes.push_back({119-i*17,float(i+1)/36.f});
  auto fixture=test_value(XmxBenchFixture::create(ctx,false,8,128,1,0,false,false,128,true,&real,&capture));
  const auto* graph=test_value(fixture->candidate->recorded_graph());
  const auto shader="inkling_moe_m1_xmx";
  const auto selected=std::ranges::find(graph->dispatches,shader,&RecordedDispatch::shader);
  test_require(selected!=graph->dispatches.end() && selected->subgroup==8,
      "replay did not select the requested matrix subgroup");
  test_require(fixture->host_input==capture.input,"benchmark silently substituted synthetic activations");
  const auto* routes=fixture->buffers[3].data<ModelMoeRoute>();
  for (uint32_t i=0;i<8;++i)
    test_require(routes[i].expert==capture.routes[i].expert && routes[i].weight==capture.routes[i].weight,
        "benchmark silently substituted synthetic routing");
  test_ok(fixture->control->run());test_ok(fixture->candidate->run());
  const auto comparison=test_value(compare_xmx_decode({fixture->buffers[8].data<float>(),9216},
      {fixture->buffers[9].data<float>(),9216}));
  test_require(comparison.acceptable() && fixture->buffers[7].data<uint32_t>()[0]==0,
      "captured replay exceeds numerical bound or does not execute XMX");
  for (const uint32_t arm:{8u,9u}) {
    xmx_screen_test::check_reference(real.raw,capture.input,capture.routes,real.gate_scale,
        {fixture->buffers[arm].data<float>(),9216},{real.parameters[0],real.parameters[1]});
    for (uint32_t i=9216;i<9232;++i)
      test_require(fixture->buffers[arm].data<float>()[i]==1234.f,"replay overwrote output guard");
  }
  test_ok(ctx.validation_status());
  for (const auto& m:fixture->candidate->measurements())
    test_require(m.diagnostics.registers<=64 && !m.diagnostics.spills && !m.diagnostics.fills,
        "replay candidate exceeded the register or spill budget");
  // The validity producer must switch to vector for an inexact plane split,
  // then admit XMX again when the original FP32 row returns.
  for (uint32_t replay=0;replay<2;++replay) {
    auto* input=fixture->buffers[0].data<float>();
    if (!replay) {std::fill_n(input,2304,0.f);input[253]=0x1p-80f;}
    else std::ranges::copy(capture.input,input);
    test_ok(fixture->control->run());test_ok(fixture->candidate->run());
    const auto difference=test_value(compare_xmx_decode({fixture->buffers[8].data<float>(),9216},
        {fixture->buffers[9].data<float>(),9216}));
    test_require(difference.acceptable() && fixture->buffers[7].data<uint32_t>()[0]==uint32_t(!replay),
        "replay did not preserve fallback/admission ownership");
  }
}

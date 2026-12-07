#include "cli.hpp"
#include "xmx_decode_bench_fixture.hpp"
#include "xmx_decode_screen.hpp"
#include "xmx_decode_replay.hpp"
#include <chrono>
#include <iomanip>
#include <iostream>

namespace zero {
namespace {
Status profile(bool counters,uint32_t splits,uint32_t workgroup,bool global,
               const std::string& model_path,const std::string& capture_path) {
  std::optional<GgufFile> model;
  std::optional<XmxDecodeRealWeights> real;
  std::optional<ModelMoeCapture> captured;
  if (!capture_path.empty()) {
    ZERO_ASSIGN(row,read_moe_capture(capture_path));captured.emplace(std::move(row));
    ZERO_ASSIGN(file,GgufFile::open(model_path));model.emplace(std::move(file));
    ZERO_ASSIGN(weights,xmx_decode_real_weights(*model,captured->physical_layer));real=weights;
    ZERO_CHECK(validate_xmx_decode_capture(*captured,*real,captured->physical_layer));
    std::cerr<<"profile_capture="<<capture_path<<" physical_layer="<<captured->physical_layer
        <<" context="<<captured->context_begin<<" token="<<captured->token<<'\n';
  }
  ZERO_ASSIGN(ctx,VkDeviceContext::create(false,counters));
  if (!ctx.xmx_moe_supported() || !ctx.xmx_anv_accumulator_layout())
    return failure("profile requires Arc 140T ANV matrix mapping",ErrorCode::unsupported);
  ZERO_ASSIGN(f,XmxBenchFixture::create(ctx,false,splits,workgroup,1,0,global,false,
      captured?128:8,bool(captured),real?&*real:nullptr,captured?&*captured:nullptr));
  std::cout<<"# queue_family="<<ctx.queue_family()<<" counters="<<counters<<'\n';
  const auto& catalog=ctx.cache_counter_catalog();
  if (counters && catalog.groups.empty()) return failure("no hardware cache counter groups",ErrorCode::unsupported);
  for (const auto& counter:catalog.counters)
    std::cerr<<"counter="<<counter.name<<" description="<<counter.description<<'\n';
  // Match the unprofiled benchmark's warm phase before changing timestamp or
  // counter instrumentation. A few milliseconds of dispatches do not match it.
  const auto warm_start=std::chrono::steady_clock::now();
  do {ZERO_CHECK(f->control->run());ZERO_CHECK(f->candidate->run());}
  while (std::chrono::steady_clock::now()-warm_start<std::chrono::seconds(2));
  ZERO_ASSIGN(qualified,compare_xmx_decode({f->buffers[8].data<float>(),9216},{f->buffers[9].data<float>(),9216}));
  if (!qualified.acceptable() || f->buffers[7].data<uint32_t>()[0])
    return failure("profiling requires numerical qualification and an admitted XMX row",ErrorCode::validation);
  for (const auto& m:f->candidate->measurements())
    std::cerr<<"profile_dispatch="<<m.name<<" grf="<<m.diagnostics.registers
        <<" spills="<<m.diagnostics.spills<<" fills="<<m.diagnostics.fills<<'\n';
  std::cout<<"group,round,arm,dispatch,gpu_us,metric,value,rejection\n"<<std::setprecision(12);
  const size_t groups=counters?catalog.groups.size():1;
  for (size_t group=0;group<groups;++group) {
    if (counters) ZERO_CHECK(ctx.set_cache_counter_group(uint32_t(group)));
    for (uint32_t round=0;round<12;++round) for (uint32_t order=0;order<2;++order) {
      const bool candidate=(round+order)%2!=0;
      auto& batch=candidate?*f->candidate:*f->control;
      ZERO_CHECK(batch.run(true));
      ZERO_ASSIGN(p,batch.profile());
      for (const auto& e:p.entries) {
        std::cout<<group<<','<<round<<','<<(candidate?"candidate":"control")<<','
            <<e.name<<','<<e.gpu_ms*1000<<",timestamp_us,"<<e.gpu_ms*1000<<",\n";
        for (const auto& v:e.cache_counters)
          std::cout<<group<<','<<round<<','<<(candidate?"candidate":"control")<<','
              <<e.name<<','<<e.gpu_ms*1000<<','<<v.counter.name<<','<<v.value<<','
              <<cache_counter_rejection(v)<<'\n';
      }
    }
  }
  ZERO_ASSIGN(comparison,compare_xmx_decode({f->buffers[8].data<float>(),9216},{f->buffers[9].data<float>(),9216}));
  std::cerr<<"profile_numerical differing="<<comparison.differing_values<<" max_abs="<<comparison.max_abs_error<<'\n';
  if (!comparison.acceptable()) return failure("profile replay changed numerical qualification",ErrorCode::validation);
  return ctx.validation_status();
}
}
}
int main(int argc,char** argv) {
  zero::CliArguments arguments(argc,argv);
  argv=arguments.argv();
  int arg=1;
  const bool counters=arg<argc && std::string_view(argv[arg])=="--counters";
  if (counters) ++arg;
  uint32_t splits=1,workgroup=32;
  bool global=false;
  if (arg<argc && std::string_view(argv[arg])!="--model") {
    if (argc-arg<2) {std::cerr<<"K_SPLITS requires WORKGROUP\n";return 1;}
    const auto k=zero::parse_number<uint32_t>(argv[arg++],"K_SPLITS");
    const auto wg=zero::parse_number<uint32_t>(argv[arg++],"WORKGROUP");
    if (!k || !wg) {std::cerr<<"invalid profile dimensions\n";return 1;}
    splits=*k;workgroup=*wg;
    if (arg<argc && std::string_view(argv[arg])=="global") {
      global=true;++arg;
    }
  }
  std::string model,capture;
  if (arg<argc) {
    if (argc-arg!=4 || std::string_view(argv[arg])!="--model" || std::string_view(argv[arg+2])!="--capture") {
      std::cerr<<"usage: xmx_decode_profile [--counters] [K_SPLITS WORKGROUP [global]] [--model FILE --capture ROW]\n";return 1;
    }
    model=argv[arg+1];capture=argv[arg+3];
    if (model.empty() || capture.empty()) {std::cerr<<"empty profile model or capture\n";return 1;}
  }
  const auto result=zero::profile(counters,splits,workgroup,global,model,capture);
  if (!result) {std::cerr<<result.error().message<<'\n';return 1;}
}

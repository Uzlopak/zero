#include "cli.hpp"
#include "xmx_decode_bench_fixture.hpp"
#include "xmx_decode_bench_stats.hpp"
#include "xmx_decode_screen.hpp"
#include "xmx_decode_replay.hpp"
#include <chrono>
#include <fstream>
#include <iomanip>
#include <iostream>
#include <optional>

namespace zero {
namespace {
using Clock=std::chrono::steady_clock;
struct Options { uint32_t banks=1,rounds=24,samples=16,splits=1,workgroup=32,tiles=1,control_workgroup=0,experts=8,layer=0; bool fallback=false,global=false,route_pack=false,device_local=false; std::string csv,gguf,capture; };
Result<Options> options(int argc,char** argv) {
  Options out;
  for (int i=1;i<argc;++i) {
    const std::string_view flag=argv[i];
    if (flag=="--fallback") {out.fallback=true;continue;}
    if (flag=="--global") {out.global=true;continue;}
    if (flag=="--route-pack") {out.route_pack=true;continue;}
    if (flag=="--device-local") {out.device_local=true;continue;}
    if (i+1>=argc) return failure("benchmark option requires a value");
    const std::string_view value=argv[++i];
    if (flag=="--csv") {out.csv=value;continue;}
    if (flag=="--model") {out.gguf=value;continue;}
    if (flag=="--capture") {out.capture=value;continue;}
    ZERO_ASSIGN(number,parse_number<uint32_t>(value,flag));
    if (flag=="--banks") out.banks=number;
    else if (flag=="--rounds") out.rounds=number;
    else if (flag=="--samples") out.samples=number;
    else if (flag=="--splits") out.splits=number;
    else if (flag=="--workgroup") out.workgroup=number;
    else if (flag=="--tiles") out.tiles=number;
    else if (flag=="--control-workgroup") out.control_workgroup=number;
    else if (flag=="--experts") out.experts=number;
    else if (flag=="--layer") out.layer=number;
    else return failure("unknown benchmark option");
  }
  if (!out.banks || out.banks>8 || out.rounds<4 || out.rounds>128 || out.rounds%2 ||
      !out.samples || out.samples>128 || out.samples%out.banks || out.csv.empty() ||
      (out.splits!=1 && out.splits!=2 && out.splits!=4 && out.splits!=8 && out.splits!=16 && out.splits!=32) ||
      !xmx_decode_workgroup_supported(out.workgroup) ||
      (out.tiles!=1 && out.tiles!=2) || (out.global && out.tiles!=1) ||
      (out.experts!=8 && out.experts!=128) ||
      (out.control_workgroup && !xmx_decode_workgroup_supported(out.control_workgroup)))
    return failure("require --csv FILE, banks 1..8, even rounds 4..128 and samples 1..128 divisible by banks");
  if (!out.capture.empty() && (out.gguf.empty() || out.experts!=128 || !out.device_local ||
      out.banks!=1 || out.fallback || out.route_pack))
    return failure("--capture requires --model, --experts 128, --device-local and one bank; synthetic fallback/route-pack are incompatible");
  return out;
}
struct Sample {double gpu=0,wall=0;};
Result<Sample> sample(std::vector<std::unique_ptr<XmxBenchFixture>>& cases,bool candidate,uint32_t count) {
  Sample result;
  for (uint32_t i=0;i<count;++i) {
    auto& batch=candidate?*cases[i%cases.size()]->candidate:*cases[i%cases.size()]->control;
    const auto start=Clock::now();ZERO_CHECK(batch.run());const auto end=Clock::now();
    ZERO_ASSIGN(time,batch.timings());
    result.gpu+=1000*time.total_ms;
    result.wall+=std::chrono::duration<double,std::micro>(end-start).count();
  }
  result.gpu/=count;result.wall/=count;
  return result;
}
Result<bool> run(const Options& o) {
  ZERO_ASSIGN(ctx,VkDeviceContext::create(false));
  if (!ctx.xmx_moe_supported() || !ctx.xmx_anv_accumulator_layout())
    return failure("benchmark requires the Arc 140T ANV matrix mapping",ErrorCode::unsupported);
  std::optional<GgufFile> model;
  std::optional<XmxDecodeRealWeights> real;
  std::optional<ModelMoeCapture> captured;
  if (!o.gguf.empty()) {
    ZERO_ASSIGN(file,GgufFile::open(o.gguf));model.emplace(std::move(file));
    ZERO_ASSIGN(view,xmx_decode_real_weights(*model,o.layer));real=view;
  }
  if (!o.capture.empty()) {
    ZERO_ASSIGN(row,read_moe_capture(o.capture));
    ZERO_CHECK(validate_xmx_decode_capture(row,*real,o.layer));
    captured.emplace(std::move(row));
    std::cerr<<"captured_context="<<captured->context_begin<<" logical="<<captured->logical_layer
        <<" physical="<<captured->physical_layer<<" token="<<captured->token
        <<" weight_identity="<<captured->weight_identity<<'\n';
  }
  std::vector<std::unique_ptr<XmxBenchFixture>> cases;
  for (uint32_t bank=0;bank<o.banks;++bank) {
    ZERO_ASSIGN(fixture,XmxBenchFixture::create(ctx,o.fallback,o.splits,o.workgroup,o.tiles,o.control_workgroup,o.global,o.route_pack,o.experts,o.device_local,real?&*real:nullptr,captured?&*captured:nullptr));cases.push_back(std::move(fixture));
  }
  bool qualified=true;
  for (auto& f:cases) {
    ZERO_CHECK(f->control->run());ZERO_CHECK(f->candidate->run());
    ZERO_ASSIGN(comparison,compare_xmx_decode({f->buffers[8].data<float>(),9216},{f->buffers[9].data<float>(),9216}));
    qualified=qualified && comparison.acceptable();
    if (!comparison.acceptable() ||
        f->buffers[7].data<uint32_t>()[0]!=uint32_t(o.fallback))
      return failure("benchmark failed its declared numerical diagnostic bound or dispatch check");
    for (size_t i=9216;i<9232;++i)
      if (f->buffers[8].data<float>()[i]!=1234 || f->buffers[9].data<float>()[i]!=1234)
        return failure("benchmark output guard was overwritten");
    std::cerr<<"numerical differing="<<comparison.differing_values<<" max_abs="<<comparison.max_abs_error<<'\n';
  }
  const auto props=ctx.properties();
  std::cerr<<"device="<<props.deviceName<<" driver="<<props.driverVersion<<" banks="<<o.banks
      <<" bytes_per_bank="<<cases[0]->buffers[1].size()<<" experts="<<o.experts<<" device_local="<<o.device_local<<" real_weights="<<bool(real)<<" captured_input="<<bool(captured)<<" layer="<<o.layer<<" fallback="<<o.fallback<<" k_splits="<<o.splits
      <<" workgroup="<<o.workgroup<<" tiles="<<o.tiles<<" global="<<o.global<<" route_pack="<<o.route_pack
      <<" control_xmx_workgroup="<<o.control_workgroup<<'\n';
  // Both arms are warmed identically; no profiler or eviction is used in timing.
  const auto warm_start=Clock::now();
  do {ZERO_CHECK(sample(cases,false,o.banks));ZERO_CHECK(sample(cases,true,o.banks));}
  while (Clock::now()-warm_start<std::chrono::seconds(2));
  std::ofstream csv(o.csv);
  if (!csv) return failure("cannot open benchmark CSV",ErrorCode::io);
  csv<<"round,order,banks,samples,baseline_gpu_us,candidate_gpu_us,baseline_wall_us,candidate_wall_us\n"<<std::setprecision(12);
  std::vector<XmxBenchPair> pairs;
  for (uint32_t round=0;round<o.rounds;++round) {
    Sample a,b;
    if (round%2==0) {ZERO_ASSIGN(v,sample(cases,false,o.samples));a=v;ZERO_ASSIGN(w,sample(cases,true,o.samples));b=w;}
    else {ZERO_ASSIGN(w,sample(cases,true,o.samples));b=w;ZERO_ASSIGN(v,sample(cases,false,o.samples));a=v;}
    pairs.push_back({a.gpu,b.gpu,a.wall,b.wall});
    csv<<round<<','<<(round%2?"BA":"AB")<<','<<o.banks<<','<<o.samples<<','
        <<a.gpu<<','<<b.gpu<<','<<a.wall<<','<<b.wall<<'\n';
  }
  csv.flush();if (!csv) return failure("writing benchmark CSV failed",ErrorCode::io);
  ZERO_ASSIGN(s,summarize_xmx_bench(pairs));
  ZERO_CHECK(ctx.validation_status());
  const char* verdict=s.q1>=1.02?"SLOWER":s.q3<=1/1.02?"FASTER":"INDISTINGUISHABLE";
  std::cout<<std::setprecision(10)<<"CORRECTNESS: "<<(qualified?"pass":"fail")
      <<"\nBASELINE_US: "<<s.baseline_gpu<<"\nTRIAL_US: "<<s.candidate_gpu
      <<"\nTIMER: full operator outer GPU timestamps; candidate includes pack and conditional fallback"
      <<(o.route_pack?"; both arms include route selection":"")
      <<"\nDIAGNOSTIC_CANDIDATE_OVER_CONTROL: "<<s.ratio<<" q1="<<s.q1<<" q3="<<s.q3
      <<"\nHOST_COMPLETION_US: baseline="<<s.baseline_wall<<" candidate="<<s.candidate_wall
      <<"\nVERDICT: "<<verdict<<"\nDONE\n";
  return qualified;
}
}
}
int main(int argc,char** argv) {
  zero::CliArguments arguments(argc,argv);
  const auto o=zero::options(argc,arguments.argv());
  if (!o) {std::cerr<<o.error().message<<'\n';return 1;}
  const auto result=zero::run(*o);
  if (!result) {std::cerr<<result.error().message<<'\n';return 1;}
  return *result?0:2;
}

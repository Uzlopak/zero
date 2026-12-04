#include "q8_int8_head.hpp"
#include "model_gpu.hpp"
#include "q8_int8_screen.hpp"
#include "xmx_decode_screen.hpp"
#include "xmx_decode_bench_stats.hpp"
#include "weight_repack.hpp"
#include <algorithm>
#include <chrono>
#include <fstream>
#include <iomanip>
#include <iostream>

namespace zero {
namespace {
using Clock=std::chrono::steady_clock;
struct Sample {double gpu,wall;};
Result<Sample> measure(KernelBatch& batch) {
  const auto start=Clock::now();ZERO_CHECK(batch.run());const auto end=Clock::now();
  ZERO_ASSIGN(t,batch.timings());
  return Sample{t.total_ms*1000,std::chrono::duration<double,std::micro>(end-start).count()};
}
Status profile_head(VkDeviceContext& ctx,KernelBatch& control,KernelBatch& candidate,std::ofstream& csv) {
  const auto& catalog=ctx.cache_counter_catalog();
  if (catalog.groups.empty()) return failure("no head cache counter groups",ErrorCode::unsupported);
  std::cerr<<"profile_queue_family="<<ctx.queue_family()<<'\n';
  for (const auto& c:catalog.counters) std::cerr<<"counter="<<c.name<<" description="<<c.description<<'\n';
  csv<<"group,round,arm,dispatch,gpu_us,metric,value,rejection\n"<<std::setprecision(12);
  for (size_t group=0;group<catalog.groups.size();++group) {
    ZERO_CHECK(ctx.set_cache_counter_group(uint32_t(group)));
    for (uint32_t round=0;round<2;++round) for (uint32_t order=0;order<2;++order) {
      const bool trial=(round+order)%2!=0;
      auto& batch=trial?candidate:control;
      ZERO_CHECK(batch.run(true));ZERO_ASSIGN(p,batch.profile());
      for (const auto& e:p.entries) for (const auto& v:e.cache_counters)
        csv<<group<<','<<round<<','<<(trial?"candidate":"control")<<','<<std::quoted(e.name)<<','
            <<e.gpu_ms*1000<<','<<std::quoted(v.counter.name)<<','<<v.value<<','
            <<std::quoted(cache_counter_rejection(v))<<'\n';
    }
  }
  return {};
}
Status run(int argc,char** argv) {
  const bool profiling=argc>1 && std::string_view(argv[argc-1])=="--profile";
  if (profiling) --argc;
  if (argc<5 || argc>8) return failure("usage: q8_int8_head_bench MODEL CAPTURE K_SPLITS NEW_CSV [WORKGROUP [plain|tiled [PLANES]]] [--profile]");
  ZERO_ASSIGN(splits,parse_number<uint32_t>(argv[3],"K_SPLITS"));
  uint32_t workgroup=128;
  if (argc>=6) {ZERO_ASSIGN(value,parse_number<uint32_t>(argv[5],"WORKGROUP"));workgroup=value;}
  const bool tiled=argc>=7 && std::string_view(argv[6])=="tiled";
  if (argc>=7 && !tiled && std::string_view(argv[6])!="plain") return failure("invalid Q8 head weight layout");
  uint32_t planes=4;
  if (argc==8) {ZERO_ASSIGN(value,parse_number<uint32_t>(argv[7],"PLANES"));planes=value;}
  if (planes!=3 && planes!=4) return failure("head prototype requires three or four activation planes");
  std::ofstream csv(argv[4],std::ios::noreplace);
  if (!csv) return failure("cannot create new head benchmark CSV",ErrorCode::io);
  ZERO_ASSIGN(file,GgufFile::open(argv[1]));
  ZERO_ASSIGN(head,q8_head_weights(file));
  ZERO_ASSIGN(row,read_head_capture(argv[2]));
  if (row.weight_identity!=head.identity || row.input.size()!=head.k || row.logits.size()!=head.n)
    return failure("Q8 head benchmark capture does not match the checkpoint",ErrorCode::validation);
  ZERO_ASSIGN(ctx,VkDeviceContext::create(false,profiling));
  std::cerr<<"device="<<ctx.properties().deviceName<<" driver="<<ctx.properties().driverVersion
      <<" context="<<row.context_begin<<" k="<<head.k<<" n="<<head.n<<" splits="<<splits
      <<" workgroup="<<workgroup<<" planes="<<planes<<" layout="<<(tiled?"tiled":"plain")<<'\n';
  if (!ctx.xmx_int8_supported() || !ctx.xmx_anv_accumulator_layout())
    return failure("head prototype requires signed INT8 XMX and the checked ANV layout",ErrorCode::unsupported);
  ZERO_ASSIGN(config,ModelConfig::create(file));
  ZERO_ASSIGN(weights,ModelWeights::create(ctx,file));
  ZERO_ASSIGN(matrix,weights.matrix("output.weight",head.k,head.n));
  ZERO_CHECK(weights.finish_preparation());
  std::optional<Buffer> tiles;
  if (tiled) {
    ZERO_ASSIGN(buffer,Buffer::device_local(ctx,head.raw.size(),VK_BUFFER_USAGE_STORAGE_BUFFER_BIT));
    tiles=std::move(buffer);
    ZERO_ASSIGN(repack,WeightRepack::create(ctx,file));
    // Treat consecutive eight-row tiles as independent repack units, keeping
    // staging bounded even though the entire vocabulary head exceeds 128 MiB.
    ZERO_CHECK(repack->xmx(head.raw,*tiles,8,head.k/64,head.n/8,false,true,true));
  }
  ZERO_ASSIGN(input,kernel_upload<float>(ctx,row.input));
  ZERO_ASSIGN(integer_input,upload_q8_int8_input(ctx,row.input));
  ZERO_ASSIGN(step,kernel_upload<uint32_t>(ctx,std::array{0u,1u,0u,0u}));
  ZERO_ASSIGN(parameters,kernel_upload<float>(ctx,std::array{head.softcap}));
  ZERO_ASSIGN(output,kernel_upload<float>(ctx,std::vector<float>(head.n+16,1234.f)));
  ZERO_ASSIGN(control,KernelBatch::create(ctx));ZERO_ASSIGN(candidate,KernelBatch::create(ctx));
  ZERO_ASSIGN(gpu,ModelGpu::create(ctx,control,config,step,1));
  ZERO_ASSIGN(reference,gpu.lm_head(input,matrix,1));
  ZERO_CHECK(record_q8_int8_head(candidate,integer_input,matrix,parameters,output,splits,workgroup,
      tiles?&*tiles:nullptr,planes));
  ZERO_CHECK(control.prepare());ZERO_CHECK(candidate.prepare());
  ZERO_CHECK(control.run());ZERO_CHECK(candidate.run());
  const std::span baseline(reference.logits->data<float>(),head.n),trial(output.data<float>(),head.n);
  ZERO_ASSIGN(captured,compare_xmx_decode(row.logits,baseline));
  ZERO_ASSIGN(comparison,compare_xmx_decode(baseline,trial));
  const auto winner=[&](std::span<const float> values) {
    return uint32_t(std::max_element(values.begin(),values.begin()+head.visible)-values.begin());
  };
  std::cerr<<"captured_reference_max_abs="<<captured.max_abs_error<<" native_max_abs="<<comparison.max_abs_error
      <<" differing="<<comparison.differing_values<<" greedy="<<winner(trial)<<'\n';
  if (!captured.acceptable() || !comparison.acceptable() || winner(baseline)!=winner(trial))
    return failure("native Q8 INT8 head failed fixed numerical/greedy qualification",ErrorCode::validation);
  for (uint32_t i=head.n;i<head.n+16;++i)
    if (output.data<float>()[i]!=1234.f) return failure("native Q8 INT8 head overwrote its output guard",ErrorCode::validation);
  for (const auto& m:candidate.measurements()) {
    const auto& d=m.diagnostics;
    std::cerr<<"resources="<<m.name<<" grf="<<d.registers<<" spills="<<d.spills<<" fills="<<d.fills<<'\n';
    if (!d.register_spill_stats || d.registers>64 || d.spills || d.fills)
      return failure("native Q8 INT8 head exceeded register/spill budget",ErrorCode::validation);
  }
  const auto start=Clock::now();
  do {ZERO_CHECK(control.run());ZERO_CHECK(candidate.run());} while (Clock::now()-start<std::chrono::seconds(2));
  if (profiling) {
    ZERO_CHECK(profile_head(ctx,control,candidate,csv));
    ZERO_ASSIGN(after,compare_xmx_decode(baseline,trial));
    if (!after.acceptable() || winner(baseline)!=winner(trial))
      return failure("profiling changed head numerical qualification",ErrorCode::validation);
    csv.close();if (!csv) return failure("writing head profile failed",ErrorCode::io);
    ZERO_CHECK(ctx.validation_status());
    std::cout<<"CORRECTNESS: pass\nSCOPE: separate cache profile, not a performance acceptance run\nDONE\n";
    return {};
  }
  csv<<"round,order,baseline_gpu_us,candidate_gpu_us,baseline_wall_us,candidate_wall_us\n"<<std::setprecision(12);
  std::vector<XmxBenchPair> pairs;
  for (uint32_t round=0;round<24;++round) {
    Sample a{},b{};
    if (round%2) {ZERO_ASSIGN(t,measure(candidate));b=t;ZERO_ASSIGN(s,measure(control));a=s;}
    else {ZERO_ASSIGN(s,measure(control));a=s;ZERO_ASSIGN(t,measure(candidate));b=t;}
    pairs.push_back({a.gpu,b.gpu,a.wall,b.wall});
    csv<<round<<','<<(round%2?"BA":"AB")<<','<<a.gpu<<','<<b.gpu<<','<<a.wall<<','<<b.wall<<'\n';
  }
  csv.close();if (!csv) return failure("writing head benchmark CSV failed",ErrorCode::io);
  ZERO_ASSIGN(stats,summarize_xmx_bench(pairs));
  ZERO_CHECK(ctx.validation_status());
  std::cout<<std::setprecision(10)<<"CORRECTNESS: pass\nBASELINE_US: "<<stats.baseline_gpu
      <<"\nTRIAL_US: "<<stats.candidate_gpu<<"\nRATIO: "<<stats.ratio<<" q1="<<stats.q1<<" q3="<<stats.q3
      <<"\nSCOPE: GPU head + softcap only; CPU activation preparation excluded; no greedy merge"
      <<"\nVERDICT: "<<(stats.q1>=1.02?"SLOWER":stats.q3<=1/1.02?"FASTER":"INDISTINGUISHABLE")<<"\nDONE\n";
  return {};
}
}
}
int main(int argc,char** argv) {
  const auto status=zero::run(argc,argv);
  if (!status) {std::cerr<<status.error().message<<'\n';return 1;}
}

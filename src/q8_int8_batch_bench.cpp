#include "q8_int8_batch.hpp"
#include "q8_head_weights.hpp"
#include "model_head_capture.hpp"
#include "model_gpu.hpp"
#include "weight_repack.hpp"
#include "xmx_decode_screen.hpp"
#include "xmx_decode_bench_stats.hpp"
#include <chrono>
#include <fstream>
#include <iomanip>
#include <iostream>
#include <cstdlib>

namespace zero {
namespace {
using Clock=std::chrono::steady_clock;
struct Sample {double gpu,wall;};
Result<Sample> measure(KernelBatch& batch) {
  const auto start=Clock::now();ZERO_CHECK(batch.run());const auto end=Clock::now();
  ZERO_ASSIGN(t,batch.timings());
  return Sample{t.total_ms*1000,std::chrono::duration<double,std::micro>(end-start).count()};
}
Status run(int argc,char** argv) {
  if (argc<6 || argc>9) return failure("usage: q8_int8_batch_bench MODEL THREE_CAPTURE_PREFIX ROWS SPLITS NEW_CSV [WG [plain|tiled|production [ACTIVE_ROWS]]]");
  ZERO_ASSIGN(rows,parse_number<uint32_t>(argv[3],"ROWS"));
  ZERO_ASSIGN(splits,parse_number<uint32_t>(argv[4],"SPLITS"));
  uint32_t wg=128;
  if (argc>=7) {ZERO_ASSIGN(value,parse_number<uint32_t>(argv[6],"WG"));wg=value;}
  const bool production=argc>=8 && std::string_view(argv[7])=="production";
  const bool plain=production || (argc>=8 && std::string_view(argv[7])=="plain");
  if (argc>=8 && !plain && std::string_view(argv[7])!="tiled") return failure("invalid batch weight layout");
  if (rows!=4 && rows!=8) return failure("batch benchmark requires four/eight rows");
  uint32_t active=rows;
  if (argc==9) {ZERO_ASSIGN(count,parse_number<uint32_t>(argv[8],"ACTIVE_ROWS"));active=count;}
  if (!active || active>rows) return failure("ACTIVE_ROWS must be between one and ROWS");
  if (production && (splits!=8 || wg!=128)) return failure("production head uses K8/WG128");
  std::ofstream csv(argv[5],std::ios::noreplace);
  if (!csv) return failure("cannot create new batch benchmark CSV",ErrorCode::io);
  ZERO_ASSIGN(file,GgufFile::open(argv[1]));ZERO_ASSIGN(head,q8_head_weights(file));
  std::vector<float> x,captured;
  for (uint32_t r=0;r<rows;++r) {
    ZERO_ASSIGN(c,read_head_capture(std::string(argv[2])+"-step"+std::to_string(r%3)+".bin"));
    if (c.weight_identity!=head.identity || c.input.size()!=head.k || c.logits.size()!=head.n)
      return failure("batch input does not match checkpoint",ErrorCode::validation);
    x.insert(x.end(),c.input.begin(),c.input.end());captured.insert(captured.end(),c.logits.begin(),c.logits.end());
    std::cerr<<"input_row="<<r<<" captured_context="<<c.context_begin<<" captured_token="<<c.token<<'\n';
  }
  ZERO_ASSIGN(ctx,VkDeviceContext::create(false));
  if (!ctx.xmx_int8_supported() || !ctx.xmx_anv_accumulator_layout()) return failure("batch requires ANV INT8 mapping",ErrorCode::unsupported);
  std::cerr<<"device="<<ctx.properties().deviceName<<" driver="<<ctx.properties().driverVersion
      <<" rows="<<rows<<" active="<<active<<" k="<<head.k<<" n="<<head.n<<" splits="<<splits<<" wg="<<wg
      <<" layout="<<(plain?"plain":"tiled")<<'\n';
  ZERO_ASSIGN(config,ModelConfig::create(file));ZERO_ASSIGN(weights,ModelWeights::create(ctx,file));
  ZERO_ASSIGN(matrix,weights.matrix("output.weight",head.k,head.n));ZERO_CHECK(weights.finish_preparation());
  std::optional<Buffer> tiled;
  if (!plain) {
    ZERO_ASSIGN(buffer,Buffer::device_local(ctx,head.raw.size(),VK_BUFFER_USAGE_STORAGE_BUFFER_BIT));
    tiled=std::move(buffer);
    ZERO_ASSIGN(repack,WeightRepack::create(ctx,file));
    ZERO_CHECK(repack->xmx(head.raw,*tiled,8,head.k/64,head.n/8,false,true,true));
  }
  ZERO_ASSIGN(input,kernel_upload<float>(ctx,x));ZERO_ASSIGN(integer_input,upload_q8_int8_batch(ctx,x,rows,head.k));
  ZERO_ASSIGN(step,kernel_upload<uint32_t>(ctx,std::array{0u,active,0u,0u}));
  ZERO_ASSIGN(params,kernel_upload<float>(ctx,std::array{head.softcap}));
  ZERO_ASSIGN(output,kernel_upload<float>(ctx,std::vector<float>(size_t(rows)*head.n+16,1234.f)));
  ZERO_ASSIGN(control,KernelBatch::create(ctx));ZERO_ASSIGN(candidate,KernelBatch::create(ctx));
  ZERO_ASSIGN(gpu,ModelGpu::create(ctx,control,config,step,rows));
  if (setenv("ZERO_Q8_HEAD_INT8","0",1)!=0) return failure("cannot select reference head");
  ZERO_ASSIGN(reference,gpu.lm_head(input,matrix,rows,production?head.visible:0));
  const Buffer* candidate_output=&output;
  std::optional<ModelGpu> production_gpu;
  ZERO_ASSIGN(control_ids,kernel_buffer(ctx,rows*4));ZERO_ASSIGN(candidate_ids,kernel_buffer(ctx,rows*4));
  if (production) {
    ZERO_ASSIGN(builder,ModelGpu::create(ctx,candidate,config,step,rows));production_gpu.emplace(std::move(builder));
    if (setenv("ZERO_Q8_HEAD_INT8","1",1)!=0) return failure("cannot select integer head");
    ZERO_ASSIGN(result,production_gpu->lm_head(input,matrix,rows,head.visible));candidate_output=result.logits;
    if (setenv("ZERO_Q8_HEAD_INT8","0",1)!=0) return failure("cannot restore head setting");
    const auto merge=[&](KernelBatch& batch,ModelHeadResult value,const Buffer& ids) -> Status {
      if (!value.partials || !value.partial_count) return failure("production head lost greedy partials");
      return batch.add("head greedy merge","inkling_greedy",{rows,head.n,head.visible,value.partial_count,INKLING_GREEDY_HEAD_MERGE},
          {1,rows,1},{{1,*value.partials},{2,ids,true},{10,step}});
    };
    ZERO_CHECK(merge(control,reference,control_ids));ZERO_CHECK(merge(candidate,result,candidate_ids));
  } else {
    ZERO_CHECK(record_q8_int8_batch(candidate,integer_input,tiled?*tiled:*matrix.payload,head.n,params,output,step,splits,wg,
        plain?matrix.scales:nullptr));
  }
  std::fill_n(candidate_output->data<float>(),size_t(rows)*head.n,1234.f);
  ZERO_CHECK(control.prepare());ZERO_CHECK(candidate.prepare());
  ZERO_ASSIGN(graph,control.recorded_graph());
  if (graph->dispatches.size()!=(production?2u:1u) || graph->dispatches[0].shader!="lm_head_q8_staged")
    return failure("batch control did not select the production staged head",ErrorCode::validation);
  ZERO_CHECK(control.run());ZERO_CHECK(candidate.run());
  const std::span baseline(reference.logits->data<float>(),size_t(active)*head.n),trial(candidate_output->data<float>(),size_t(active)*head.n);
  ZERO_ASSIGN(original,compare_xmx_decode(std::span(captured).first(size_t(active)*head.n),baseline));
  ZERO_ASSIGN(comparison,compare_xmx_decode(baseline,trial));
  std::cerr<<"captured_m1_vs_batch="<<original.max_abs_error<<" candidate_max_abs="<<comparison.max_abs_error<<'\n';
  if (!original.acceptable() || !comparison.acceptable()) return failure("batch failed fixed numerical bound",ErrorCode::validation);
  for (uint32_t r=0;r<active;++r) {
    const auto a=baseline.subspan(size_t(r)*head.n,head.visible),b=trial.subspan(size_t(r)*head.n,head.visible);
    const auto winner=[](auto values){return std::max_element(values.begin(),values.end())-values.begin();};
    if (winner(a)!=winner(b)) return failure("batch changed a greedy winner",ErrorCode::validation);
    if (production && control_ids.data<int32_t>()[r]!=candidate_ids.data<int32_t>()[r])
      return failure("production greedy merge disagrees",ErrorCode::validation);
  }
  for (size_t j=size_t(active)*head.n;j<size_t(rows)*head.n;++j)
    if (candidate_output->data<float>()[j]!=1234.f) return failure("batch wrote an inactive output row",ErrorCode::validation);
  for (size_t j=size_t(rows)*head.n;j<size_t(rows)*head.n+16;++j)
    if (output.data<float>()[j]!=1234.f) return failure("batch wrote output guard",ErrorCode::validation);
  for (const auto& m:candidate.measurements()) {
    const auto& d=m.diagnostics;
    std::cerr<<"grf="<<d.registers<<" spills="<<d.spills<<" fills="<<d.fills<<'\n';
    if (!d.register_spill_stats || d.registers>64 || d.spills || d.fills) return failure("batch resource bound failed",ErrorCode::validation);
  }
  const auto start=Clock::now();
  do {ZERO_CHECK(control.run());ZERO_CHECK(candidate.run());} while (Clock::now()-start<std::chrono::seconds(2));
  csv<<"round,order,baseline_gpu_us,candidate_gpu_us,baseline_wall_us,candidate_wall_us\n"<<std::setprecision(12);
  std::vector<XmxBenchPair> pairs;
  for (uint32_t round=0;round<24;++round) {
    Sample a{},b{};
    if (round%2) {ZERO_ASSIGN(t,measure(candidate));b=t;ZERO_ASSIGN(s,measure(control));a=s;}
    else {ZERO_ASSIGN(s,measure(control));a=s;ZERO_ASSIGN(t,measure(candidate));b=t;}
    pairs.push_back({a.gpu,b.gpu,a.wall,b.wall});
    csv<<round<<','<<(round%2?"BA":"AB")<<','<<a.gpu<<','<<b.gpu<<','<<a.wall<<','<<b.wall<<'\n';
  }
  csv.close();if (!csv) return failure("writing batch benchmark failed",ErrorCode::io);
  ZERO_ASSIGN(stats,summarize_xmx_bench(pairs));ZERO_CHECK(ctx.validation_status());
  std::cout<<std::setprecision(10)<<"CORRECTNESS: pass\nBASELINE_US: "<<stats.baseline_gpu
      <<"\nTRIAL_US: "<<stats.candidate_gpu<<"\nRATIO: "<<stats.ratio<<" q1="<<stats.q1<<" q3="<<stats.q3
      <<"\nSCOPE: "<<(production?"production GPU preparation + guarded heads + softcap + greedy partials/merge":"batched GPU head + softcap; CPU preparation excluded; no greedy merge")
      <<"; assembled M1 capture inputs"
      <<"\nVERDICT: "<<(stats.q1>=1.02?"SLOWER":stats.q3<=1/1.02?"FASTER":"INDISTINGUISHABLE")<<"\nDONE\n";
  return {};
}
}
}
int main(int argc,char** argv) {
  const auto result=zero::run(argc,argv);
  if (!result) {std::cerr<<result.error().message<<'\n';return 1;}
}

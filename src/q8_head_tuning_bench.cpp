#include "model_gpu.hpp"
#include "model_head_capture.hpp"
#include "q8_head_weights.hpp"
#include "q8_codec.hpp"
#include "specialization_ids.hpp"
#include "xmx_decode_screen.hpp"
#include "xmx_decode_bench_stats.hpp"
#include <algorithm>
#include <array>
#include <bit>
#include <chrono>
#include <cmath>
#include <fstream>
#include <iomanip>
#include <iostream>

namespace zero {
namespace {
using Clock=std::chrono::steady_clock;
struct Sample {double gpu,wall;};
[[nodiscard]] Result<Sample> measure(KernelBatch& batch) {
  const auto start=Clock::now();ZERO_CHECK(batch.run());const auto end=Clock::now();
  ZERO_ASSIGN(t,batch.timings());
  return Sample{t.total_ms*1000,std::chrono::duration<double,std::micro>(end-start).count()};
}
[[nodiscard]] Status run(int argc,char** argv) {
  const bool inspect=argc==7 && std::string_view(argv[6])=="--inspect";
  if(argc!=6 && argc!=7)return failure("usage: q8_head_tuning_bench MODEL CAPTURE CONTROL_SHADER CANDIDATE_SHADER NEW_CSV [4|16|--inspect]");
  uint32_t calls_per_arm=4;
  if(argc==7 && !inspect) {ZERO_ASSIGN(count,parse_number<uint32_t>(argv[6],"CALLS_PER_ARM"));calls_per_arm=count;}
  if(calls_per_arm!=4 && calls_per_arm!=16)return failure("head tuning calls per arm must be 4 or 16");
  std::ofstream csv(argv[5],std::ios::noreplace);
  if(!csv)return failure("cannot create head tuning CSV",ErrorCode::io);
  ZERO_ASSIGN(file,GgufFile::open(argv[1]));ZERO_ASSIGN(head,q8_head_weights(file));
  ZERO_ASSIGN(capture,read_head_capture(argv[2]));
  if(capture.weight_identity!=head.identity || capture.input.size()!=head.k || capture.logits.size()!=head.n ||
      head.k!=2304 || head.n<128 || !head.visible || head.visible>head.n)
    return failure("tuning capture/checkpoint shape or identity mismatch",ErrorCode::validation);
  ZERO_ASSIGN(ctx,VkDeviceContext::create(false));
  ZERO_ASSIGN(config,ModelConfig::create(file));ZERO_ASSIGN(weights,ModelWeights::create(ctx,file));
  ZERO_ASSIGN(matrix,weights.matrix("output.weight",head.k,head.n));ZERO_CHECK(weights.finish_preparation());
  ZERO_ASSIGN(input,kernel_upload<float>(ctx,capture.input));
  constexpr uint32_t tile=INKLING_Q8_DECODE_HEAD_TILE;
  const uint32_t groups=(head.n+tile-1)/tile,partials=(head.visible+tile-1)/tile;
  ZERO_ASSIGN(params,kernel_upload<uint32_t>(ctx,std::array{std::bit_cast<uint32_t>(head.softcap),head.visible,partials,0u}));
  ZERO_ASSIGN(step,kernel_upload<uint32_t>(ctx,std::array{0u,1u,0u,0u}));
  std::vector<Buffer> logits,winners,ids;std::vector<KernelBatch> batches;
  for(uint32_t arm=0;arm<2;++arm) {
    ZERO_ASSIGN(out,kernel_upload<float>(ctx,std::vector<float>(head.n+16,1234.f)));logits.push_back(std::move(out));
    ZERO_ASSIGN(win,kernel_upload<uint32_t>(ctx,std::vector<uint32_t>(partials*2+16,0xa5a5a5a5)));winners.push_back(std::move(win));
    ZERO_ASSIGN(id,kernel_upload<int32_t>(ctx,std::array{-1234,-1234}));ids.push_back(std::move(id));
    ZERO_ASSIGN(batch,KernelBatch::create(ctx));ZERO_CHECK(batch.set_scope({"M1 Q8 head + greedy merge"}));
    // Same head ABI, tile, buffers and production KernelBatch recording as
    // ModelGpu::lm_head_reference; both arms differ only in the shader module.
    ZERO_CHECK(batch.add("LM head",std::string(argv[3+arm]),{1,head.k,head.n,1,INKLING_Q8_HEAD_EPILOGUE},{groups,1,1},
        {{0,input},{1,*matrix.payload},{2,*matrix.scales},{3,logits.back(),true},{4,params},{5,winners.back(),true}}));
    ZERO_CHECK(batch.add("greedy merge","inkling_greedy",{1,head.n,head.visible,partials,INKLING_GREEDY_HEAD_MERGE},{1,1,1},
        {{1,winners.back()},{2,ids.back(),true},{10,step}}));
    ZERO_CHECK(batch.prepare());ZERO_CHECK(batch.run());
    for(const auto& m:batch.measurements()) {
      const auto& d=m.diagnostics;
      if(!d.register_spill_stats || d.subgroup_size!=8 || d.registers>48 || d.spills || d.fills)
        return failure("head tuning resource gate",ErrorCode::validation);
      std::cerr<<"resource arm="<<arm<<" shader="<<m.name<<" grf="<<d.registers<<" slm="<<d.slm_bytes
          <<" spills="<<d.spills<<" fills="<<d.fills<<'\n';
    }
    batches.push_back(std::move(batch));
  }
  const auto qualify=[&]() -> Status {
    const std::span control(logits[0].data<float>(),head.n),trial(logits[1].data<float>(),head.n);
    ZERO_ASSIGN(original,compare_xmx_decode(capture.logits,control));ZERO_ASSIGN(diff,compare_xmx_decode(control,trial));
    if(!original.acceptable() || !diff.acceptable())return failure("head capture/control/candidate numerical screen",ErrorCode::validation);
    const int32_t winner=int32_t(std::max_element(control.begin(),control.begin()+head.visible)-control.begin());
    for(uint32_t arm=0;arm<2;++arm) {
      if(ids[arm].data<int32_t>()[0]!=winner || ids[arm].data<int32_t>()[1]!=-1234)
        return failure("head tuning greedy/ID guard",ErrorCode::validation);
      for(uint32_t j=head.n;j<head.n+16;++j)if(logits[arm].data<float>()[j]!=1234.f)
        return failure("head tuning output guard",ErrorCode::validation);
      for(uint32_t j=partials*2;j<partials*2+16;++j)if(winners[arm].data<uint32_t>()[j]!=0xa5a5a5a5)
        return failure("head tuning partial guard",ErrorCode::validation);
    }
    std::cerr<<"max_abs="<<diff.max_abs_error<<" differing="<<diff.differing_values<<" winner="<<winner<<'\n';
    // Independent original-format FP64 spot dots, outside every timer.
    std::vector<float> decoded(head.k);
    for(uint32_t row:{0u,17u,uint32_t(winner),head.n-1}) {
      ZERO_CHECK(q8_decode_row(head.raw.subspan(size_t(row)*(head.k/32)*34,(head.k/32)*34),decoded));
      double dot=0;for(uint32_t k=0;k<head.k;++k)dot+=double(decoded[k])*capture.input[k];
      if(head.softcap>0)dot=head.softcap*std::tanh(dot/head.softcap);
      for(uint32_t arm=0;arm<2;++arm)if(std::abs(double(logits[arm].data<float>()[row])-dot)>2e-5)
        return failure("head tuning independent FP64 spot oracle",ErrorCode::validation);
    }
    return {};
  };
  ZERO_CHECK(qualify());
  std::cerr<<"device="<<ctx.properties().deviceName<<" driver="<<ctx.properties().driverVersion
      <<" context="<<capture.context_begin<<" grid="<<groups<<" tile="<<tile<<" partials="<<partials
      <<" weights="<<head.raw.size()<<" control="<<argv[3]<<" candidate="<<argv[4]<<'\n';
  if(inspect) {
    ZERO_CHECK(ctx.validation_status());csv<<"inspection_only,no_timing_verdict\n";csv.close();
    if(!csv)return failure("head inspection CSV write",ErrorCode::io);
    std::cout<<"CORRECTNESS: pass\nSCOPE: separate ISA inspection\nDONE\n";return {};
  }
  const auto warm=Clock::now();
  do {ZERO_CHECK(batches[0].run());ZERO_CHECK(batches[1].run());}while(Clock::now()-warm<std::chrono::seconds(2));
  csv<<"round,order,baseline_gpu_us,candidate_gpu_us,baseline_wall_us,candidate_wall_us\n"<<std::setprecision(12);
  std::ofstream calls(std::string(argv[5])+".calls",std::ios::noreplace);
  if(!calls)return failure("cannot create per-call head tuning CSV",ErrorCode::io);
  calls<<"round,order,arm,call,gpu_us,wall_us\n"<<std::setprecision(12);
  std::vector<XmxBenchPair> pairs;
  for(uint32_t round=0;round<24;++round) {
    std::array<Sample,2> sample{};
    for(uint32_t i=0;i<2;++i) {
      const auto arm=round%2?1-i:i;
      for(uint32_t call=0;call<calls_per_arm;++call) {
        ZERO_ASSIGN(t,measure(batches[arm]));sample[arm].gpu+=t.gpu/calls_per_arm;sample[arm].wall+=t.wall/calls_per_arm;
        calls<<round<<','<<(round%2?"BA":"AB")<<','<<arm<<','<<call<<','<<t.gpu<<','<<t.wall<<'\n';
      }
    }
    pairs.push_back({sample[0].gpu,sample[1].gpu,sample[0].wall,sample[1].wall});
    csv<<round<<','<<(round%2?"BA":"AB")<<','<<sample[0].gpu<<','<<sample[1].gpu<<','<<sample[0].wall<<','<<sample[1].wall<<'\n';
  }
  ZERO_CHECK(qualify());ZERO_CHECK(ctx.validation_status());
  csv.close();if(!csv)return failure("head tuning CSV write",ErrorCode::io);
  calls.close();if(!calls)return failure("per-call head tuning CSV write",ErrorCode::io);
  ZERO_ASSIGN(stats,summarize_xmx_bench(pairs));
  if(stats.q1>=1.02 || stats.q3<=1/1.02)
    std::cout<<std::setprecision(12)<<"SPEEDUP: "<<1/stats.ratio<<'\n';
  std::cout<<"TIMER: GPU ALL_COMMANDS per complete head+merge; AB/BA means of "<<calls_per_arm<<" calls; 24 pairs\n";
  std::cout<<std::setprecision(10)<<"CORRECTNESS: pass\nBASELINE_US: "<<stats.baseline_gpu
      <<"\nTRIAL_US: "<<stats.candidate_gpu<<"\nRATIO: "<<stats.ratio<<" q1="<<stats.q1<<" q3="<<stats.q3
      <<"\nSCOPE: GPU M1 Q8 head + softcap + local argmax + greedy merge; "<<calls_per_arm<<" calls/arm averaged per pair; same immutable weights; no CPU preparation"
      <<"\nVERDICT: "<<(stats.q1>=1.02?"SLOWER":stats.q3<=1/1.02?"FASTER":"INDISTINGUISHABLE")<<"\nDONE\n";
  return {};
}
}
}
int main(int argc,char** argv) {const auto result=zero::run(argc,argv);if(result)return 0;std::cerr<<result.error().message<<'\n';return 1;}

#include "q8_head_stream.hpp"
#include "q8_head_weights.hpp"
#include "model_head_capture.hpp"
#include "model_gpu.hpp"
#include "xmx_decode_screen.hpp"
#include "xmx_decode_bench_stats.hpp"
#include <chrono>
#include <cstring>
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
Status run(int argc,char** argv) {
  if (argc!=5) return failure("usage: q8_head_stream_bench MODEL CAPTURE NEW_CSV CHUNKS");
  ZERO_ASSIGN(chunks,parse_number<uint32_t>(argv[4],"CHUNKS"));
  if (chunks!=4 && chunks!=8 && chunks!=16 && chunks!=32) return failure("stream chunks must be 4/8/16/32");
  std::ofstream csv(argv[3],std::ios::noreplace);
  if (!csv) return failure("cannot create read-stream CSV",ErrorCode::io);
  ZERO_ASSIGN(file,GgufFile::open(argv[1]));ZERO_ASSIGN(head,q8_head_weights(file));
  ZERO_ASSIGN(captured,read_head_capture(argv[2]));
  if (captured.weight_identity!=head.identity || captured.input.size()!=head.k || captured.logits.size()!=head.n)
    return failure("read-stream capture/checkpoint mismatch",ErrorCode::validation);
  ZERO_ASSIGN(ctx,VkDeviceContext::create(false));
  ZERO_ASSIGN(config,ModelConfig::create(file));ZERO_ASSIGN(weights,ModelWeights::create(ctx,file));
  ZERO_ASSIGN(matrix,weights.matrix("output.weight",head.k,head.n));ZERO_CHECK(weights.finish_preparation());
  const uint32_t words=uint32_t(uint64_t(head.k)*head.n/4);
  const uint32_t groups=((words+3)/4+128*chunks-1)/(128*chunks);
  std::vector<uint32_t> expected(size_t(groups)*8,0);
  // Independent CPU traversal of original GGUF bytes, skipping each FP16
  // scale. Unsigned sums intentionally wrap, matching integer GPU addition.
  for (uint32_t w=0;w<words;++w) {
    uint32_t value;std::memcpy(&value,head.raw.data()+size_t(w/8)*34+2+(w%8)*4,4);
    const uint32_t vector=w/4;
    expected[(vector/(128*chunks))*8+(vector%128)/16]+=value;
  }
  ZERO_ASSIGN(sums,kernel_upload<uint32_t>(ctx,std::vector<uint32_t>(expected.size()+16,0xa5a5a5a5)));
  ZERO_ASSIGN(input,kernel_upload<float>(ctx,captured.input));
  ZERO_ASSIGN(step,kernel_upload<uint32_t>(ctx,std::array{0u,1u,0u,0u}));
  ZERO_ASSIGN(control,KernelBatch::create(ctx));ZERO_ASSIGN(stream,KernelBatch::create(ctx));
  ZERO_ASSIGN(gpu,ModelGpu::create(ctx,control,config,step,1));
  ZERO_ASSIGN(output,gpu.lm_head(input,matrix,1));
  ZERO_CHECK(record_q8_head_stream(stream,*matrix.payload,words,sums,chunks));
  ZERO_CHECK(control.prepare());ZERO_CHECK(stream.prepare());
  ZERO_CHECK(control.run());ZERO_CHECK(stream.run());
  ZERO_ASSIGN(comparison,compare_xmx_decode(captured.logits,{output.logits->data<float>(),head.n}));
  if (!comparison.acceptable()) return failure("read-stream control failed numerical qualification",ErrorCode::validation);
  for (size_t j=0;j<expected.size();++j)
    if (sums.data<uint32_t>()[j]!=expected[j]) return failure("real-weight stream checksum mismatch",ErrorCode::validation);
  for (size_t j=expected.size();j<expected.size()+16;++j)
    if (sums.data<uint32_t>()[j]!=0xa5a5a5a5) return failure("stream wrote output guard",ErrorCode::validation);
  for (const auto& m:stream.measurements()) {
    const auto& d=m.diagnostics;
    std::cerr<<"stream_grf="<<d.registers<<" spills="<<d.spills<<" fills="<<d.fills<<'\n';
    if (!d.register_spill_stats || d.subgroup_size!=16 || d.registers>64 || d.spills || d.fills)
      return failure("stream resource bound failed",ErrorCode::validation);
  }
  std::cerr<<"device="<<ctx.properties().deviceName<<" driver="<<ctx.properties().driverVersion
      <<" k="<<head.k<<" n="<<head.n<<" chunks="<<chunks<<" payload_bytes="<<uint64_t(words)*4
      <<" head_weight_bytes="<<head.raw.size()<<" context="<<captured.context_begin<<'\n';
  const auto start=Clock::now();
  do {ZERO_CHECK(control.run());ZERO_CHECK(stream.run());} while (Clock::now()-start<std::chrono::seconds(2));
  csv<<"round,order,head_gpu_us,stream_gpu_us,head_wall_us,stream_wall_us\n"<<std::setprecision(12);
  std::vector<XmxBenchPair> pairs;
  for (uint32_t round=0;round<24;++round) {
    Sample a{},b{};
    if (round%2) {ZERO_ASSIGN(t,measure(stream));b=t;ZERO_ASSIGN(s,measure(control));a=s;}
    else {ZERO_ASSIGN(s,measure(control));a=s;ZERO_ASSIGN(t,measure(stream));b=t;}
    pairs.push_back({a.gpu,b.gpu,a.wall,b.wall});
    csv<<round<<','<<(round%2?"BA":"AB")<<','<<a.gpu<<','<<b.gpu<<','<<a.wall<<','<<b.wall<<'\n';
  }
  csv.close();if (!csv) return failure("writing stream diagnostic failed",ErrorCode::io);
  ZERO_ASSIGN(stats,summarize_xmx_bench(pairs));ZERO_CHECK(ctx.validation_status());
  std::cout<<std::setprecision(10)<<"CORRECTNESS: pass\nHEAD_US: "<<stats.baseline_gpu
      <<"\nREAD_US: "<<stats.candidate_gpu<<"\nREAD_OVER_HEAD: "<<stats.ratio<<" q1="<<stats.q1<<" q3="<<stats.q3
      <<"\nHEAD_USEFUL_GBPS: "<<double(head.raw.size())/stats.baseline_gpu/1000
      <<"\nREAD_USEFUL_GBPS: "<<double(words)*4/stats.candidate_gpu/1000
      <<"\nSCOPE: same Q8 payload allocation; stream omits scales, matrix math, activations and softcap"
      <<"\nVERDICT: DIAGNOSTIC_DIFFERENT_OPERATIONS\nDONE\n";
  return {};
}
}
}
int main(int argc,char** argv) {
  const auto result=zero::run(argc,argv);
  if (!result) {std::cerr<<result.error().message<<'\n';return 1;}
}

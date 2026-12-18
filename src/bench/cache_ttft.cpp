// Fixed slot assignments make the source of every repeated prompt unambiguous.
#include "serve/backend.hpp"
#include "serve/scheduler.hpp"
#include <barrier>
#include <iostream>
#include <thread>

using namespace zero;
using namespace zero::serve;
namespace {
using Clock=std::chrono::steady_clock;
struct Row {
  std::vector<int32_t> ids;
  double ms=0;
  uint32_t cached=0;
  Status status;
};
using Wave=std::vector<Row>;
using Prompts=std::vector<std::vector<uint32_t>>;

struct Slot {
  ScheduledModel model;
  Session session;
  Slot(ServeModel& runner,SequenceScheduler& scheduler,uint32_t context)
      :model(runner,scheduler),session(model,context,[](int32_t){return false;}) {}
};
using Slots=std::vector<std::unique_ptr<Slot>>;

Result<Wave> measure(Slots& slots,const Prompts& prompts,size_t shift) {
  const size_t n=prompts.size();
  Wave rows(n);
  Clock::time_point start;
  std::barrier ready(std::ptrdiff_t(n),[&]() noexcept {start=Clock::now();});
  const auto run=[&](size_t slot) {
    const auto index=(slot+shift)%n;
    auto& row=rows[index];
    SamplingParams params;
    params.temperature=0;params.seed=42;params.max_tokens=4;
    ready.arrive_and_wait();
    auto result=slots[slot]->session.run(prompts[index],params,[&](int32_t id)->Result<bool> {
      if (row.ids.empty()) row.ms=std::chrono::duration<double,std::milli>(Clock::now()-start).count();
      row.ids.push_back(id);
      return true;
    });
    slots[slot]->model.inactive();
    if (!result) row.status=std::unexpected(result.error());
    else row.cached=result->cached_tokens;
  };
  std::vector<std::jthread> workers;
  for (size_t i=1;i<n;++i) workers.emplace_back(run,i);
  run(0);workers.clear();
  for (auto& row:rows) {
    ZERO_CHECK(row.status);
    if (row.ids.size()!=4 || row.ms<=0) return failure("incomplete sample");
  }
  return rows;
}

Status benchmark(int argc,char** argv) {
  if (argc<4 || argc>6) return failure("usage: qwen4_cache_ttft MODEL PLE 2|4 [--resident] [--baseline|--stress]");
  bool resident=false,baseline=false,stress=false;
  for (int i=4;i<argc;++i) {
    const std::string_view flag=argv[i];
    if (flag=="--resident" && !resident) resident=true;
    else if (flag=="--baseline" && !baseline && !stress) baseline=true;
    else if (flag=="--stress" && !baseline && !stress) stress=true;
    else return failure("unknown, duplicate or incompatible benchmark option");
  }
  const auto count=std::string_view(argv[3]);
  if (count!="2" && count!="4") return failure("expected 2 or 4 sequences");
  BackendOptions options;
  options.parallel=count=="2"?2:4;options.context=512;options.gguf=argv[1];
  const std::string expert_slots=resident?"0":"64";
  options.qwen4={"--ple",argv[2],"-ctk","nvfp4","-ctv","nvfp4","--expert-cache-max-slots",expert_slots,
                 "--cache-ram","2048","--ctx-checkpoints","2"};
  ZERO_ASSIGN(engine,load_engine(options));
  const auto configured=engine.info.find("max_expert_cache_slots_per_layer");
  if (configured==engine.info.end() || configured->second!=expert_slots)
    return failure("unexpected expert cache configuration");
  const size_t n=options.parallel;
  if (engine.sequences.size()+1!=n) return failure("incorrect sequence count");
  SequenceScheduler scheduler;
  Slots slots;
  for (size_t i=0;i<n;++i)
    slots.push_back(std::make_unique<Slot>(i?*engine.sequences[i-1]:*engine.model,scheduler,engine.context));
  std::cout<<"parallel,repeat,source,slot,prompt,cached,ttft_ms,t0,t1,t2,t3\n";
  for (uint32_t rep=stress?4u:0u;rep<=(stress?4u:5u);++rep) {
    Prompts prompts(n);
    for (size_t i=0;i<n;++i) {
      auto& p=prompts[i];
      p.push_back(50+rep*4+uint32_t(i));
      for (uint32_t j=0;j<320;++j) p.push_back(100+(j*7)%2000);
    }
    ZERO_ASSIGN(cold,measure(slots,prompts,0));
    const auto record=[&](const Wave& rows,std::string_view source,size_t shift,uint32_t expected)->Status {
      for (size_t i=0;i<n;++i) {
        const auto& row=rows[i];
        if (row.cached!=expected || row.ids!=cold[i].ids)
          return failure(std::string(source)+" unexpected cached prefix or token mismatch, cached="+std::to_string(row.cached));
        if (!rep) continue;
        std::cout<<n<<','<<rep<<','<<source<<','<<(i+n-shift)%n<<','<<i<<','<<row.cached<<','<<row.ms;
        for (auto id:row.ids) std::cout<<','<<id;
        std::cout<<'\n';
      }
      std::cout.flush();
      return {};
    };
    ZERO_CHECK(record(cold,"cold",0,0));
    // Repeated waves of the fourth fixture exercise mixed-position joint batches.
    // Keep an initial series on the original slots to isolate local restores.
    for (unsigned wave=0;wave<(stress?180u:2u);++wave) {
      const auto shift=stress?(wave<96?0u:wave%2):(rep+wave)%2;
      ZERO_ASSIGN(repeat,measure(slots,prompts,shift));
      ZERO_CHECK(record(repeat,shift?"cross":"same",shift,baseline && shift?0:320));
    }
  }
  return {};
}
}
int main(int argc,char** argv) {
  const auto result=benchmark(argc,argv);
  if (!result) {std::cerr<<result.error().message<<'\n';return 1;}
  return 0;
}

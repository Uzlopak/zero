#include "bench/bench.hpp"
#include "bench/backend.hpp"
#include "core/test_support.hpp"
#include <algorithm>
#include <cmath>
#include <sstream>

using namespace zero;
namespace {
InferenceBenchOptions parse(std::initializer_list<std::string_view> args) {
  return test_value(parse_inference_bench(args));
}
struct Fake final : InferenceBenchBackend {
  uint32_t pos=0, resets=0, pending=0;
  double time=0;
  std::vector<std::string> events;
  std::vector<uint32_t> tokens;
  [[nodiscard]] Status reset() override { events.push_back("reset"); ++resets; pos=0; pending=0; return {}; }
  [[nodiscard]] Status prefill(std::span<const uint32_t> ids,bool logits) override {
    events.push_back("p"+std::to_string(ids.size())+(logits?"L":""));
    test_require(ids.size()<=UINT32_MAX-pos && ids.size()<=UINT32_MAX-pending,"fake prefill overflow");
    tokens.insert(tokens.end(),ids.begin(),ids.end()); pos+=uint32_t(ids.size()); pending+=uint32_t(ids.size()); return {};
  }
  [[nodiscard]] Status forward(uint32_t id) override {
    events.push_back("f"); tokens.push_back(id); ++pos; ++pending; return {};
  }
  [[nodiscard]] Status synchronize() override {
    events.push_back("sync"); time+=pending; pending=0; return {};
  }
  uint32_t position() const override { return pos; }
  ExpertReads expert_reads() const override { return {tokens.size(),tokens.size()*2}; }
  double now() { test_require(pending==0,"timer sampled before asynchronous work completed");
    events.push_back("clock"); return time; }
};
void options() {
  test_require(!parse_inference_bench(std::vector<std::string_view>{"-m","m","--precise-prefill"}),
      "obsolete prefill option accepted");
  test_require(!parse({"-m","m"}).expert_activity && parse({"-m","m","--expert-activity"}).expert_activity,
      "expert collection is opt-in");
  test_require(!parse_inference_bench(std::vector<std::string_view>{"-m","m","--expert-activity","--expert-activity"}),
      "duplicate expert activity flag");
  test_require(parse({"-m","m","--draft"}).draft,"MTP cache maintenance option lost");
  test_require(!parse_inference_bench(std::vector<std::string_view>{"-m","m","--draft","--draft"}),
      "duplicate MTP option accepted");
  const auto sampled=parse({"-m","m","--temp","0.7","--top-p","1","--seed","123"});
  test_require(sampled.temperature==0.7 && sampled.top_p==1 && sampled.seed==123,"sampling options lost");
  const auto filtered=parse({"-m","m","--dry-multiplier","0.8","--top-k","40","--min-p","0.1",
      "--xtc-probability","0.2","--seed","123","--samplers","min_p,top_k","-o","json"});
  test_require(filtered.filters.top_k==40 && filtered.filters.min_p==.1 && filtered.filters.advanced.seed==123 &&
               filtered.filters.advanced.dry_multiplier==.8,"replay GPU sampling filters on fixed inputs");
  std::ostringstream settings;
  write_inference_bench(settings,filtered,{},{});
  test_require(settings.str().contains(R"("dry_multiplier":0.8)") && settings.str().contains(R"("samplers":["min_p","top_k")"),
               "benchmark JSON preserves filter settings");
  const auto defaults=parse({"--model","model"});
  test_require(!defaults.penalties.enabled(),"unexpected default penalty");
  auto invalid=defaults;
  invalid.penalties.repeat_penalty=0;
  test_require(!inference_bench_cases(invalid),"invalid programmatic penalty accepted");
  const auto p=parse({"-m","m","--repeat-penalty","1.25","--repeat-last-n","-1",
                      "--presence-penalty","-2","--frequency-penalty","0.125"}).penalties;
  test_require(p.enabled() && p.repeat_penalty==1.25f && p.repeat_last_n==-1 &&
               p.presence_penalty==-2.f && p.frequency_penalty==0.125f,"penalty options lost");
  for (const auto& args:{std::vector<std::string_view>{"-m","m","--repeat-penalty","0"},
       {"-m","m","--repeat-last-n","-2"},{"-m","m","--frequency-penalty","2.1"},
       {"-m","m","--presence-penalty","-2.1"},{"-m","m","--repeat-last-n"},
       {"-m","m","--presence-penalty","1","--presence-penalty","0"}})
    test_require(!parse_inference_bench(args),"invalid penalty accepted");
  const auto tests=test_value(inference_bench_cases(defaults));
  test_require(tests.size()==2 && tests[0].name()=="pp512" && tests[1].name()=="tg128",
               "defaults must schedule independent pp and tg");
  test_require(defaults.batch==2048 && defaults.ubatch==512 && defaults.repetitions==5,
               "incorrect batching/repetition defaults");
  auto combined=parse({"-m","m","-pg","512,128","--seed","18446744073709551615","-o","json"});
  test_require(test_value(inference_bench_cases(combined)).size()==1 && combined.json && combined.seed==UINT64_MAX,
               "explicit pg must select combined workload without implicit defaults");
  test_require(test_value(inference_bench_cases(parse({"-m","m","-p","7","-n","3","-pg","5,2"}))).size()==3,
               "explicit independent tests alongside pg lost");
  test_require(test_value(inference_bench_cases(parse({"-m","m","-p","0"}))).front().name()=="tg128",
               "zero prompt did not disable independent pp");
  for (const auto& args : {std::vector<std::string_view>{"-m","m","-p","0","-n","0"},
       {"-m","m","-ub","65"},{"-m","m","-ub","2048"},{"-m","m","-b","0"},
       {"-m","m","-r","0"},{"-m","m","-p","-1"},{"-m","m","-pg","2,0"},
       {"-m","m","-pg","2,3,4"},{"-m","m","--seed","bad"},{"-m","m","-o","csv"},
       {"-m","m","-p"},{"-m","m","--bogus"},{"-m","m","-p","1","--n-prompt","2"}})
    test_require(!parse_inference_bench(args),"invalid options accepted");
  for (const auto& args:{std::vector<std::string_view>{"-m","m","--temp","nan"},
       {"-m","m","--temp","-1"},{"-m","m","--top-p","0"},{"-m","m","--top-p","1.1"}})
    test_require(!parse_inference_bench(args),"invalid sampling options accepted");
  auto depth=parse({"-m","m","-p","7","-n","3","-d","4","-b","3","-ub","64"});
  test_require(test_value(inference_bench_capacity(depth,11))==11,"independent capacities added together");
  test_require(!inference_bench_capacity(depth,10),"context overflow accepted");
  depth.depth=UINT32_MAX;
  test_require(!inference_bench_capacity(depth,UINT32_MAX),"capacity arithmetic overflow");
}
void execution() {
  auto o=parse({"-m","m","-p","7","-n","3","-b","3","-ub","64","-r","2"});
  Fake f;
  const auto results=test_value(run_inference_bench(o,{11,5},f,[&]{return f.now();}));
  test_require(results.size()==2 && f.pos==3,"tg inherited prompt state");
  test_require(f.resets==6,"warmup and repetitions must start fresh");
  test_require(results[0].samples.size()==2 && results[0].samples[0].seconds==7 &&
               results[1].samples[0].seconds==3,"wrong measured token count or warmup included");
  test_require(results[0].mean==1 && results[0].stddev==0,"wrong throughput statistics");
  const auto clocks=std::ranges::count(f.events,"clock");
  test_require(clocks==8,"wrong number of timed intervals");
  const auto start=std::ranges::find(f.events,"clock")-f.events.begin();
  const std::vector<std::string> prompt{"clock","p3","p3","p1L","sync","clock"};
  test_require(size_t(start)+prompt.size()<=f.events.size(),"missing prompt timing events");
  test_require(std::equal(prompt.begin(),prompt.end(),f.events.begin()+start),"logical final batch or timer order incorrect");
  const auto gen=std::ranges::find(f.events.begin()+start+6,f.events.end(),"f");
  test_require(gen!=f.events.end(),"no generation warmup");
  test_require(std::ranges::all_of(f.tokens,[](auto id){return id<11;}),"synthetic IDs escaped vocabulary");
  test_require(f.tokens.size()==28,"warmup or measured processed-token count incorrect");
  test_require(f.tokens.front()==5,"prompt missing BOS");
  test_require(f.tokens[21]==5 && f.tokens[22]==5 && f.tokens[25]==5,
               "generation must start with BOS in warmup and every repetition");
  Fake repeat;
  test_value(run_inference_bench(o,{11,5},repeat,[&]{return repeat.now();}));
  test_require(repeat.tokens==f.tokens,"seed not reproducible");
  o.seed=1; Fake different;
  test_value(run_inference_bench(o,{11,5},different,[&]{return different.now();}));
  test_require(different.tokens!=f.tokens,"seed has no effect");
  test_require(!run_inference_bench(o,{0,{}},f),"empty vocabulary accepted");
  test_require(!run_inference_bench(o,{3,3},f),"invalid BOS accepted");
}
void qwen_options() {
  const auto filtered=parse({"-m","m","--dry-multiplier","0.8","--top-k","40","--min-p","0.1",
      "--xtc-probability","0.2","--seed","123","--samplers","min_p,top_k","-o","json"});
  test_require(filtered.filters.top_k==40 && filtered.filters.min_p==.1 && filtered.filters.advanced.seed==123 &&
               filtered.filters.advanced.dry_multiplier==.8,"replay GPU sampling filters on fixed inputs");
  std::ostringstream settings;
  write_inference_bench(settings,filtered,{},{});
  test_require(settings.str().contains(R"("dry_multiplier":0.8)") && settings.str().contains(R"("samplers":["min_p","top_k")"),
               "benchmark JSON preserves filter settings");
  const auto defaults=parse({"-m","m"});
  test_require(!defaults.ubatch_set,"ubatch must default to the architecture choice");
  const auto o=parse({"-m","m","-ub","16"});
  test_require(o.ubatch==16 && o.ubatch_set,"Qwen ubatch lost");
  test_require(parse({"-m","m","--ple","e"}).engram=="e" && defaults.engram.empty(),"--ple lost");
  test_require(defaults.max_expert_cache==0 && parse({"-m","m","--expert-cache-max-slots","0"}).max_expert_cache==0,
      "resident loading should be the default");
  test_require(parse({"-m","m","--expert-cache-max-slots","256"}).max_expert_cache==256,"expert cache size lost");
  test_require(parse({"-m","m","--experts-cache-max-slots","64"}).max_expert_cache==64,"plural cache spelling");
  test_require(parse({"-m","m","--expert-cache-unpacked-path","dir","--expert-cache-max-slots","64"})
               .expert_cache_unpacked_path=="dir","expert directory lost");
  const auto tuned=parse({"-m","m","--expert-cache-memory-reserve-mib","0","--expert-cache-read-threads","3"});
  test_require(defaults.expert_cache_memory_reserve_mib==2048 && defaults.expert_cache_read_threads==16 &&
               tuned.expert_cache_memory_reserve_mib==0 && tuned.expert_cache_read_threads==3,"expert settings");
  test_require(defaults.eviction_idle_seconds==300 &&
               parse({"-m","m","--expert-cache-idle-timeout","0"}).eviction_idle_seconds==0 &&
               parse({"-m","m","--expert-cache-idle-timeout","15"}).eviction_idle_seconds==15,"idle timeout lost");
  for (const auto& args:{std::vector<std::string_view>{"-m","m","--expert-cache-max-slots"},
       {"-m","m","--experts-cache-max-slots","3","--expert-cache-max-slots","64"},
       {"-m","m","--expert-cache-unpacked-path","dir"},{"-m","m","--expert-cache-max-slots","8","--expert-cache-unpacked-path",""},
       {"-m","m","--expert-cache-read-threads","0"},{"-m","m","--expert-cache-read-threads","769"},
       {"-m","m","--expert-cache-memory-reserve-mib","-1"},{"-m","m","--expert-cache-read-threads"},
       {"-m","m","--expert-cache-memory-reserve-mib","1","--expert-cache-memory-reserve-mib","2"},
       {"-m","m","--expert-cache-idle-timeout"},{"-m","m","--expert-cache-idle-timeout","-1"},
       {"-m","m","--expert-cache-idle-timeout","10","--expert-cache-idle-timeout","60"},
       {"-m","m","--expert-cache-max-slots","-1"},{"-m","m","--expert-cache-max-slots","257"},
       {"-m","m","--expert-cache-max-slots","64","--expert-cache-max-slots","32"}})
    test_require(!parse_inference_bench(args),"invalid expert cache option accepted");
  test_require(defaults.kv==KvCacheType::f32,"the KV cache defaults to FP32");
  test_require(parse({"-m","m","-ctk","nvfp4","--cache-type-v","nvfp4"}).kv==KvCacheType::nvfp4,"-ctk/-ctv nvfp4 lost");
  test_require(!parse_inference_bench(std::vector<std::string_view>{"-m","m","-ctk","nvfp4"}),"accepted NVFP4 keys alone");
  test_require(!parse_inference_bench(std::vector<std::string_view>{"-m","m","-ctk","f16","-ctv","f16"}),"accepted f16");
}
void depth_and_combined() {
  const auto o=parse({"-m","m","-pg","7,3","-d","4","-b","3","-r","2"});
  Fake f;
  const auto results=test_value(run_inference_bench(o,{1,0},f,[&]{return f.now();}));
  test_require(results.size()==1 && results[0].test.tokens()==10 && f.pos==14,"pg lost shared context");
  test_require(results[0].samples[0].seconds==10,"depth or warmup counted in elapsed time");
  const auto first=std::ranges::find(f.events,"clock")-f.events.begin();
  const std::vector<std::string> expected{"reset","p3","p1","sync","clock","p3","p3","p1L",
      "f","sync","f","sync","f","sync","sync","clock"};
  test_require(first>=4 && size_t(first-4)+expected.size()<=f.events.size(),"missing combined timing events");
  test_require(std::equal(expected.begin(),expected.end(),f.events.begin()+first-4),"combined timing/sync order incorrect");
  // Every token is the same special ID: EOS-like IDs must never end a test.
  test_require(std::ranges::all_of(f.tokens,[](auto id){return id==0;}),"one-token vocabulary broken");
  Fake bos;
  test_value(run_inference_bench(o,{11,5},bos,[&]{return bos.now();}));
  test_require(bos.tokens.size()==40,"combined warmup or measured token count incorrect");
  // Warmup consumes depth=4, prompt=7, generation=1. Each measured replay
  // consumes 4+7+3. Each phase has its own first synthetic input.
  for (const size_t index:{0u,4u,11u,12u,16u,23u,26u,30u,37u})
    test_require(bos.tokens[index]==5,"BOS missing at the start of a synthetic phase");
  InferenceBenchMetadata meta{"quoted\"model","qwen4exp","NVFP4/Q8_0","gpu","build",14,1,0};
  std::ostringstream json; auto output=o; output.json=true; output.max_expert_cache=64;
  output.eviction_idle_seconds=15;
  output.expert_cache_memory_reserve_mib=4096;
  output.expert_cache_read_threads=3;
  output.penalties=parse({"-m","m","--repeat-penalty","1.25","--repeat-last-n","-1",
                          "--presence-penalty","-2","--frequency-penalty","0.125"}).penalties;
  meta.expert_cache_file="model.experts";
  write_inference_bench(json,output,meta,results);
  for(auto field:{"\"repeat_penalty\": 1.25","\"repeat_last_n\": -1","\"presence_penalty\": -2",
                  "\"frequency_penalty\": 0.125"})
    test_require(json.str().contains(field),"JSON lost penalty setting");
  test_require(json.str().contains("\"expert_requests\": 10, \"experts_read\": 20"),
               "expert reads must exclude depth, warmup and previous repetitions");
  test_require(json.str().contains("\"max_expert_cache_slots_per_layer\": 64"),"missing expert cache metadata");
  test_require(json.str().contains("\"eviction_idle_seconds\": 15"),"missing idle timeout metadata");
  test_require(json.str().contains("\"expert_cache_file\": \"model.experts\""),"missing packed file in report");
  test_require(json.str().contains("\"expert_cache_memory_reserve_mib\": 4096") &&
               json.str().contains("\"expert_cache_read_threads\": 3"),"missing expert tuning metadata");
  std::ostringstream markdown; output.json=false;
  write_inference_bench(markdown,output,meta,results);
  for(auto field:{"repeat-penalty 1.25","repeat-last-n -1","presence-penalty -2","frequency-penalty 0.125"})
    test_require(markdown.str().contains(field),"greedy Markdown lost penalty setting");
  test_require(markdown.str().contains("64 slots per layer"),"missing expert cache size");
  for (auto key : {"\"seconds\"","\"tokens_per_second\"","\"seed\"","\"stddev\"","quoted\\\"model"})
    test_require(json.str().find(key)!=std::string::npos,"JSON omitted raw data or escaping");
}
void statistics_and_failures() {
  auto o=parse({"-m","m","-p","0","-n","3","-r","2"});
  Fake f; size_t tick=0;
  const double ticks[]{0,2,2,3};
  const auto results=test_value(run_inference_bench(o,{7,{}},f,[&]{
    test_require(f.pending==0,"timer stopped before work completed");
    test_require(tick<std::size(ticks),"unexpected extra timer sample"); return ticks[tick++];
  }));
  test_require(results[0].mean==2.25 && std::abs(results[0].stddev-std::sqrt(1.125))<1e-12,
               "must average rates and use N-1 for sample variance");
  Fake bad_clock;
  test_require(!run_inference_bench(o,{7,{}},bad_clock,[]{return 0.;}),"nonpositive duration accepted");
  o.repetitions=1; Fake one;
  test_require(test_value(run_inference_bench(o,{7,{}},one,[&]{return one.now();}))[0].stddev==0,
               "single repetition must use zero stddev convention");
  struct Broken final : InferenceBenchBackend {
    uint32_t pos=0; bool fail_sync=false, fail_reset=false;
    [[nodiscard]] Status reset() override { if (fail_reset) return failure("reset failure"); return {}; }
    [[nodiscard]] Status prefill(std::span<const uint32_t> ids,bool) override {
      test_require(ids.size()<=UINT32_MAX-pos,"broken backend prefill overflow");
      pos+=uint32_t(ids.size()); return {};
    }
    [[nodiscard]] Status forward(uint32_t) override { ++pos; return {}; }
    [[nodiscard]] Status synchronize() override { if (fail_sync) return failure("sync failure",ErrorCode::level_zero); return {}; }
    uint32_t position() const override { return pos; }
  } broken;
  test_require(!run_inference_bench(o,{7,{}},broken),"non-resetting backend accepted");
  broken.pos=0; broken.fail_sync=true;
  const auto failed=run_inference_bench(o,{7,{}},broken);
  test_require(!failed && failed.error().code==ErrorCode::level_zero,"synchronization failure swallowed");
  broken.fail_sync=false; broken.fail_reset=true;
  const auto reset_failed=run_inference_bench(o,{7,{}},broken);
  test_require(!reset_failed && reset_failed.error().message=="reset failure","reset failure swallowed");
}
void selected_token_validation() {
  struct Model {
    bool valid=true;
    uint32_t pos=0, checks=0;
    uint32_t configured=0;
    double temperature=0,top_p=0;
    uint64_t seed=0;
    void reset() { pos=0; }
    PenaltyParams penalties{};
    [[nodiscard]] Status set_sampling(double t,double p,uint64_t s,PenaltyParams adjustments) {
      ++configured;temperature=t;top_p=p;seed=s;penalties=adjustments;return {};
    }
    [[nodiscard]] Status prefill(std::span<const uint32_t> ids) { pos+=uint32_t(ids.size()); return {}; }
    [[nodiscard]] Status forward(uint32_t) { ++pos; return {}; }
    [[nodiscard]] Result<int32_t> selected() {
      ++checks;
      if (!valid) return failure("invalid logits",ErrorCode::validation);
      return 0;
    }
    uint32_t position() const { return pos; }
  } model;
  InferenceBenchOptions sampled;sampled.temperature=0.7;sampled.top_p=1;sampled.seed=123;
  sampled.penalties.repeat_penalty=1.25f;
  InferenceBenchRunnerBackend sampled_backend(model,sampled);
  test_ok(sampled_backend.reset());model.penalties={};test_ok(sampled_backend.reset());
  test_require(model.penalties.repeat_penalty==1.25f,"repetition lost penalty settings");
  test_require(model.configured==2 && model.temperature==0.7 && model.top_p==1 && model.seed==123,
      "warmup/repetition must reset sampler configuration and seed outside timing");
  InferenceBenchRunnerBackend backend(model);
  const uint32_t ids[]{1,2};
  test_ok(backend.prefill(ids,true));
  test_ok(backend.forward(3));
  test_require(model.checks==2,"benchmark must validate selected tokens");
  model.valid=false;
  test_require(!backend.prefill(ids,true),"benchmark accepted invalid prefill logits");
  test_require(!backend.forward(3),"benchmark accepted invalid generation logits");
}
void observation() {
  const auto o=parse({"-m","m","-p","0","-n","3","-r","2"});
  Fake f;
  struct Observer final:InferenceBenchObserver {
    Fake& f; bool failed=false,end_failed=false;
    explicit Observer(Fake& from):f(from){}
    [[nodiscard]] Status begin(const InferenceBenchCase& c,uint32_t r) override {
      test_require(c.generation==3 && r<2,"wrong observation boundary");
      f.events.push_back("observe start");return failed?failure("capture start failed"):Status{};
    }
    [[nodiscard]] Status end() override {f.events.push_back("observe end");return end_failed?failure("capture end failed"):Status{};}
  } observer(f);
  test_value(run_inference_bench(o,{7,{}},f,[&]{return f.now();},&observer));
  test_require(std::ranges::count(f.events,"observe start")==2 &&
      std::ranges::count(f.events,"observe end")==2,"warmup observed or repetition omitted");
  const auto start=std::ranges::find(f.events,"observe start")-f.events.begin();
  test_require(f.events[size_t(start)+1]=="clock","observation start is timed");
  const auto stop=std::ranges::find(f.events,"observe end")-f.events.begin();
  test_require(stop>0 && f.events[size_t(stop)-1]=="clock","observation end is timed");
  observer.failed=true;
  test_require(!run_inference_bench(o,{7,{}},f,[&]{return f.now();},&observer),"capture failure lost");
  observer.failed=false;observer.end_failed=true;
  test_require(!run_inference_bench(o,{7,{}},f,[&]{return f.now();},&observer),"capture end failure lost");
}

}
int main() { observation(); options(); qwen_options(); execution(); depth_and_combined(); statistics_and_failures(); selected_token_validation(); }

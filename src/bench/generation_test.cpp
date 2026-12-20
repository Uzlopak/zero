#include "bench/generation.hpp"
#include "core/test_support.hpp"
#include "serve/fake.hpp"
#include <algorithm>
#include <sstream>
#include <simdjson.h>

using namespace zero;
using namespace zero::generation;
namespace {
Result<Options> parse(std::initializer_list<std::string_view> extra) {
  std::vector<std::string_view> args={"-m","example.gguf","--ple","table","--prompt-file","code.txt"};
  args.insert(args.end(),extra);
  return parse_options(args);
}
void options() {
  const auto streamed=test_value(parse({"--expert-cache-max-slots","16","--parallel","2"}));
  const auto flags2=backend_options(streamed,configurations(streamed).front());
  test_require(flags2.parallel==2 && std::ranges::contains(flags2.qwen4,"16"),"keep one expert budget for both sequences");
  const auto o=test_value(parse({"--modes","plain,mtp,ngram+dflash2","-md","drafter",
    "--parallel","1,2","-d","0,100","--spec-draft-n-max","1,3","--request-file","tool.json","--seed","42","-o","json",
    "--warmups","2"}));
  test_require(o.depths==std::vector<uint32_t>{0,100} && o.files.size()==2 && o.files.back().request &&
    o.json && o.sampling.seed==42 && o.warmups==2,"depth, fixtures and sampling");
  const auto configs=configurations(o);
  test_require(configs.size()==10 && configs[0].width==0 && configs[0].mode=="plain" &&
    configs.back().parallel==2 && configs.back().width==3,"sweep plain once per concurrency level");
  const auto backend=backend_options(o,configs.back());
  const auto& flags=backend.qwen4;
  test_require(backend.gguf=="example.gguf" && backend.parallel==2 &&
    std::ranges::contains(flags,"--cache-ram") && std::ranges::contains(flags,"--model-draft") &&
    std::ranges::contains(flags,"--spec-ngram-size-n"),"stacked drafter reaches backend");
  const auto server=test_value(parse({"--spec-type","ngram-mod,draft-mtp"}));
  test_require(configurations(server).front().mode=="ngram+mtp","server spellings");
  auto advanced=test_value(parse({"--dry-multiplier","0.8","--typical","0.9","--seed","13","--samplers","xtc,dry"}));
  test_require(advanced.sampling.filters.advanced.typical_p==.9 && advanced.sampling.filters.advanced.seed==13,
               "preserve advanced sampling options in generation benchmarks");
  test_require(!parse({"--draft","--spec-synth-len","2","--typical","0.8"}),"synthetic samples cannot exercise filters");
  const auto filtered_run=test_value(parse({"--top-k","32","--min-p","0.05"}));
  test_require(filtered_run.sampling.filters.top_k==32 && filtered_run.sampling.filters.min_p==0.05,
    "real generation supports sampling filters");
  test_require(test_value(parse({"--draft","--spec-ngram-size-n","7"})).modes.front()=="ngram+mtp","stacked MTP");
  test_require(!parse({"--spec-type","draft-dflash2"}) && !parse({"--modes","other"}) &&
    !parse({"--modes","mtp","--spec-draft-n-max","4"}) && !parse({"--modes","plain","--spec-draft-n-max","1"}) &&
    !parse({"--parallel","0"}) && !parse({"--parallel","1,9"}) && !parse({"--parallel","1,1"}) &&
    !parse({"-d","0,"}) && !parse({"-d","-1"}) && !parse({"-n","0"}) &&
    !parse({"--temp","nan"}) && !parse({"--top-p","0"}) && !parse({"-r","0"}) && !parse({"--top-k","-1"}) &&
    !parse({"--min-p","nan"}) && !parse({"--min-p","1.01"}) && !parse({"--top-k","1","--top-k","2"}) &&
    !parse({"--spec-type","draft-mtp","--modes","plain"}) && !parse({"--profile"}) &&
    !parse({"--depth-file","x"}) && !parse({"--warmups","-1"}),"invalid options rejected");
  test_require(!parse_options({}),"requires a model");
  const auto synthetic=test_value(parse({"--draft","--spec-synth-rates","1,0.5,0.5","-o","json"}));
  const auto backend_synth=backend_options(synthetic,configurations(synthetic).front());
  test_require(backend_synth.synthetic_rates==std::vector<double>{1,.5,.5},"unconditional acceptance distribution");
  test_require(!parse({"--spec-synth-len","2"}) && !parse({"--draft","--spec-synth-len","5"}) &&
    !parse({"--draft","--spec-synth-len","2","--top-k","32"}) &&
    !parse({"--draft","--spec-synth-len","2","--min-p","0.01"}) &&
    !parse({"--draft","--spec-synth-rates","1,0,1"}) &&
    !parse({"--draft","--spec-synth-rates","1,0,0","--spec-synth-len","1"}),"synthetic options fail before loading");
  auto fake=serve::fake_engine();
  test_require(!prepare(fake,synthetic,{"constrained.json",true},
    R"({"messages":[{"role":"user","content":"x"}],"response_format":{"type":"json_object"}})"),
    "synthetic output cannot be used with constrained requests");
  for (const auto option:{"top_k","min_p","logprobs","logit_bias"}) {
    const auto body=R"({"messages":[{"role":"user","content":"x"}],")"+std::string(option)+R"(":1})";
    test_require(!prepare(fake,synthetic,{"filtered.json",true},body),"no sampler overrides in synthetic fixtures");
  }
  auto filtered=synthetic;
  filtered.sampling.filters.bias.emplace(42,1.f);
  test_require(!prepare(fake,filtered,{"code.txt",false},"hello"),"synthetic sampler default rejected");
  fake.reasoning_end.reset();
  test_require(!prepare(fake,o,{"thinking.json",true},
    R"({"messages":[{"role":"user","content":"x"}],"enable_thinking":true,"reasoning_budget":4})"),
    "reasoning budgets require a model closing marker");
  Sample sample;
  sample.seconds=1.;
  sample.rows.push_back({{}, {7,8,9}});
  std::ostringstream result;
  report(result,synthetic,configurations(synthetic).front(),synthetic.files.front(),0,std::span(&sample,1));
  test_require(result.str().contains(R"("synthetic_acceptance":true)") && !result.str().contains("token_ids"),
    "synthetic result is clearly distinct");
}
class Draft final : public serve::ServeModel {
 public:
  Status configure(const serve::SamplingParams&) override {return {};}
  Status feed(std::span<const uint32_t> tokens,size_t) override {position+=tokens.size();return {};}
  Result<int32_t> select(std::span<const uint32_t> tokens) override {
    position+=tokens.size();
    return 'a';
  }
  Status rewind(uint32_t p) override {position=p;return {};}
  uint32_t draft_width() const override {return 2;}
  serve::Speculation speculation() const override {return counts;}
  Result<std::vector<uint32_t>> draft(uint32_t pending) override {
    if (pending!='a') return failure("pending token changed");
    counts.proposed+=2;
    ++counts.accepted;
    ++counts.proposed_at[0];
    ++counts.proposed_at[1];
    ++counts.accepted_at[0];
    return std::vector<uint32_t>{'b','c'};
  }
  serve::Speculation counts{};
  size_t position=999;
};
void draft() {
  const auto options=test_value(parse({"--draft","-n","3"}));
  auto engine=serve::fake_engine(256);
  auto model=std::make_unique<Draft>();
  const auto* state=model.get();
  engine.model=std::move(model);
  auto fixture=test_value(prepare(engine,options,{"code.txt",false},"hello"));
  const uint32_t prefix[]={1,2,3};
  auto result=test_value(measure(engine,fixture,prefix));
  const auto& row=result.rows.front();
  test_require(state->position==9 && row.stats.prompt_tokens==6 && row.stats.decode_passes==1 &&
    row.tokens==std::vector<int32_t>{'a','b','c'} && row.stats.drafts.proposed==2 &&
    row.stats.drafts.accepted==1 && row.stats.drafts.proposed_at[1]==1,"untimed depth and actual draft selection");
}
void sample() {
  const auto o=test_value(parse({"-n","3","--parallel","2","-o","json","--top-k","11","--min-p","0.03"}));
  auto engine=serve::fake_engine(256,2);
  engine.info["max_expert_cache_slots_per_layer"]="0";
  auto prepared=test_value(prepare(engine,o,{"code.txt",false},"hello"));
  test_require(prepared.prompt.size()==6 && prepared.request.sampling.filters.top_k==11 &&
    prepared.request.sampling.filters.min_p==0.03,"chat template markers and server sampling defaults");
  test_require(!prepare(engine,o,{"bad.json",true},"{") &&
      !prepare(engine,o,{"bad.json",true},R"({"messages":[{"role":"user","content":"x"}],"max_tokens":5})"),
      "request fixtures cannot secretly override benchmark parameters");
  const auto config=configurations(o).front();
  // One cold fake wave exercises the production sessions, without timing loops or a GPU.
  auto measured=test_value(measure(engine,prepared,{}));
  test_require(measured.rows.size()==2 && measured.rows[0].tokens==std::vector<int32_t>{104,101,108} &&
    measured.rows[0].tokens==measured.rows[1].tokens && measured.rows[0].stats.cached_tokens==0 &&
    measured.rows[0].stats.finish==serve::Finish::length,"real generation emits selected tokens on each sequence");
  auto& stats=measured.rows[0].stats;
  stats.drafts.proposed=2;stats.drafts.accepted=1;
  stats.drafts.proposed_at[0]=1;stats.drafts.proposed_at[1]=1;stats.drafts.accepted_at[0]=1;
  std::ostringstream wire;
  report(wire,o,config,o.files.front(),0,std::span(&measured,1));
  simdjson::dom::parser parser;
  simdjson::dom::element record;
  const auto json=wire.str();
  test_require(!parser.parse(json).get(record),"JSON generation result");
  uint64_t field=0;
  test_require(!record.at_pointer("/top_k").get(field) && field==11 &&
    !record.at_pointer("/runtime/max_expert_cache_slots_per_layer").get(field) && !field &&
    record.at_pointer("/runtime/expert_cache_file").is_null() &&
    !record.at_pointer("/samples/0/paired_prefill_batches").get(field) && !field &&
    !record.at_pointer("/samples/0/output_tokens").get(field) && field==6 &&
    !record.at_pointer("/samples/0/accepted_at/0").get(field) && field==1 &&
    !record.at_pointer("/samples/0/requests/0/completion_tokens").get(field) && field==3,
    "actual output, draft acceptance by position and per-sequence counts");
  engine.context=8;
  test_require(!measure(engine,prepared,{}),"context must fit the entire generation budget");
}
}
int main() {options();sample();draft();}

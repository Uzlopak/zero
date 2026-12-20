#include "bench/generation.hpp"
#include "core/file_read.hpp"
#include "serve/json.hpp"
#include "serve/tool_schema.hpp"

#include <algorithm>
#include <barrier>
#include <chrono>
#include <fstream>
#include <iostream>
#include <simdjson.h>
#include <thread>

namespace zero::generation {
namespace {
[[nodiscard]] Result<std::string> read(const std::string& path) {
  std::ifstream input(path,std::ios::binary);
  ZERO_ASSIGN(data,read_text(input,path));
  if (data.empty()) return failure("empty generation fixture: "+path);
  return data;
}
[[nodiscard]] Result<std::vector<uint32_t>> prefix(serve::ServeEngine& engine,const Options& options) {
  const size_t count=std::ranges::max(options.depths);
  if (!count) return std::vector<uint32_t>{};
  if (count>=engine.context) return failure("context is smaller than the requested depth");
  std::string text;
  if (!options.depth_file.empty()) {
    ZERO_ASSIGN(data,read(options.depth_file));text=std::move(data);
  } else {
    for (size_t i=0;text.size()<count*10;++i)
      text+="Record "+std::to_string(i)+". The garden path runs beside a stone wall and a small pond.\n";
  }
  ZERO_ASSIGN(ids,engine.tokenize(text));
  if (ids.size()<count) return failure("depth text does not contain enough tokens for -d");
  return std::vector<uint32_t>(ids.begin(),ids.begin()+std::ptrdiff_t(count));
}
[[nodiscard]] Status validate(serve::ServeEngine& engine,const Prepared& fixture,Row& row) {
  if (row.stats.interrupted || row.stats.cached_tokens || row.stats.completion_tokens!=row.tokens.size() ||
      row.stats.prompt_tokens!=fixture.prompt.size()) return failure("unexpected generation or a reused prompt");
  const auto& request=fixture.request;
  std::unique_ptr<serve::ReplyParser> parser;
  if (request.grammar) {
    ZERO_ASSIGN(p,serve::constrained_parser(request));parser=std::move(p);
  } else parser=engine.parser(fixture.chat,request);
  const auto check=[&](const serve::ReplyDelta& part)->Status {
    for (const auto& call:part.calls) ZERO_CHECK(serve::validate_tool_call(call,request.validators));
    row.calls+=part.calls.size();
    return {};
  };
  for (const auto token:row.tokens) {
    ZERO_ASSIGN(piece,engine.piece(token));
    ZERO_ASSIGN(part,parser->push(token,piece));ZERO_CHECK(check(part));
  }
  ZERO_ASSIGN(tail,parser->finish(row.stats.finish==serve::Finish::length));
  return check(tail);
}
}

Result<Prepared> prepare(serve::ServeEngine& engine,const Options& options,const File& file,std::string_view body) {
  std::string wrapped;
  if (file.request) {
    simdjson::dom::parser parser;
    simdjson::dom::object root;
    if (parser.parse(body.data(),body.size()).get(root)) return failure("request fixture needs a JSON object");
    for (auto [key,item]:root) {
      if (key!="messages" && key!="tools" && key!="tool_choice" && key!="response_format" &&
          key!="reasoning_effort" && key!="enable_thinking" && key!="reasoning_budget")
        return failure("unsupported fixture option: "+std::string(key));
    }
  } else {
    wrapped="{\"messages\":[{\"role\":\"user\",\"content\":"+serve::json_quote(body)+"}]}";
    body=wrapped;
  }
  serve::RequestDefaults defaults{options.sampling,false,engine.fill_empty_assistant,engine.named_effort};
  ZERO_ASSIGN(request,serve::parse_chat_request(body,defaults));
  if (!options.synthetic.empty() && (request.grammar || !request.validators.empty() || request.thinking ||
      request.sampling.filters.enabled()))
    return failure("synthetic acceptance needs plain text without tools, reasoning, constraints or sampler filters");
  if (request.thinking && request.sampling.reasoning_budget>=0) {
    if (!engine.reasoning_end) return failure("model has no reasoning end token");
    request.sampling.reasoning_end=engine.reasoning_end;
  }
  ZERO_ASSIGN(chat,engine.encode_chat(request.template_json));
  if (chat.tokens.empty()) return failure("empty tokenized prompt");
  std::vector<uint32_t> prompt(chat.tokens.begin(),chat.tokens.end());
  return Prepared{std::move(request),std::move(chat),std::move(prompt),!options.synthetic.empty()};
}

Result<Sample> measure(serve::ServeEngine& engine,const Prepared& fixture,std::span<const uint32_t> depth) {
  const auto& params=fixture.request.sampling;
  if (depth.size()+fixture.prompt.size()+params.max_tokens>engine.context)
    return failure("context cannot hold depth, prompt and requested generation");
  std::vector<serve::ServeModel*> models{engine.model.get()};
  for (const auto& peer:engine.sequences) models.push_back(peer.get());
  Sample sample;
  if (auto it=engine.info.find("max_expert_cache_slots_per_layer");it!=engine.info.end()) {
    ZERO_ASSIGN(slots,parse_number<uint32_t>(it->second,"expert slots"));
    sample.expert_slots=slots;
    sample.expert_file=engine.expert_cache_file;
  }
  sample.rows.resize(models.size());
  for (size_t i=0;i<models.size();++i) {
    auto& model=*models[i];
    sample.rows[i].tokens.reserve(params.max_tokens);
    ZERO_CHECK(model.rewind(0));
    ZERO_CHECK(model.constrain(fixture.request.grammar.get()));
    if (depth.empty()) continue;
    ZERO_CHECK(model.configure(params));
    if (!model.prefill_chunk()) return failure("invalid prefill capacity");
    for (auto rest=depth;!rest.empty();) {
      const auto n=std::min(rest.size(),model.prefill_chunk());
      ZERO_CHECK(model.feed(rest.first(n),SIZE_MAX));
      rest=rest.subspan(n);
    }
  }

  // Every wave starts with new sessions. The untimed prefix already occupies
  // model positions, so the session's output budget excludes those positions.
  using Clock=std::chrono::steady_clock;
  serve::SequenceScheduler scheduler;
  std::vector<Status> status(models.size());
  Clock::time_point start,end;
  std::barrier ready(std::ptrdiff_t(models.size()),[&]() noexcept {start=Clock::now();});
  std::barrier done(std::ptrdiff_t(models.size()),[&]() noexcept {end=Clock::now();});
  std::vector<std::jthread> workers;
  const auto run=[&](size_t i) {
    auto& row=sample.rows[i];
    serve::ScheduledModel model(*models[i],scheduler);
    auto stop=engine.is_stop;
    if (fixture.synthetic) stop=[](int32_t){return false;};
    serve::Session session(model,engine.context-uint32_t(depth.size()),stop,{},engine.message_starts);
    auto sampling=params;
    sampling.seed+=i;
    serve::SequenceScheduler::PromptScope active(models.size()>1?&scheduler:nullptr);
    ready.arrive_and_wait();
    auto result=session.run(fixture.prompt,sampling,[&](int32_t id)->Result<bool>{
      if (!fixture.synthetic) row.tokens.push_back(id);
      return true;
    });
    model.inactive();
    done.arrive_and_wait();
    if (result) row.stats=std::move(*result);
    else status[i]=std::unexpected(result.error());
  };
  for (size_t i=1;i<models.size();++i) workers.emplace_back(run,i);
  run(0);
  workers.clear();
  sample.seconds=std::chrono::duration<double>(end-start).count();
  if (!(sample.seconds>0)) return failure("invalid benchmark interval",ErrorCode::internal);
  const auto joint=scheduler.joint_stats();
  sample.joint_batches=joint.batches;
  sample.paired_prefill_batches=joint.prefill_batches;
  for (const auto& s:status) ZERO_CHECK(s);
  for (auto& row:sample.rows) {
    if (!fixture.synthetic) ZERO_CHECK(validate(engine,fixture,row));
    else if (row.stats.interrupted || row.stats.cached_tokens || row.stats.completion_tokens!=params.max_tokens)
      return failure("synthetic wave ended early or reused a prompt");
  }
  return sample;
}
}

namespace zero {
Result<int> run_generation_bench(std::span<const std::string_view> args) {
  using namespace generation;
  ZERO_ASSIGN(o,parse_options(args));
  if (o.help) {
    std::cout<<"zero bench --generate -m MODEL --ple FILE [--prompt-file TEXT | --request-file JSON]...\n"
      "  --modes LIST           plain,mtp,ngram,dflash2,ngram+mtp,ngram+dflash2\n"
      "  --model-draft DIR      required for DFlash2\n"
      "  --parallel LIST        sequences 1..8 (default 1)\n"
      "  --spec-draft-n-max LIST  maximum drafts 1..7 (MTP up to 3)\n"
      "  --spec-ngram-size-n N  n-gram length 1..64 (default 6)\n"
      "  --spec-synth-len L | --spec-synth-rates P0,P1,...  benchmark-only synthetic acceptance, invalid output\n"
      "  -d LIST [--depth-file FILE]  untimed context lengths (default 0)\n"
      "  --warmups N            discarded waves per configuration and fixture (default 0)\n"
      "  -c N   context (8192)   -n N   output limit (128)   -r N   measured waves (3)\n"
      "  --seed N --temp T --top-p P -ctk TYPE -ctv TYPE -o markdown|json\n"
      "  --top-k K --min-p P --typical-p P --xtc-probability P --xtc-threshold P --samplers LIST\n"
      "  --dry-multiplier N --dry-base N --dry-allowed-length N --dry-penalty-last-n N --dry-sequence-breaker STR\n"
      "See docs/generation-benchmark.md for fixture, timing and acceptance conventions.\n";
    return 0;
  }
  std::vector<std::string> inputs;
  if (!o.synthetic.empty()) std::cerr<<"Synthetic acceptance enabled. Results are timing diagnostics only.\n";
  for (const auto& file:o.files) {ZERO_ASSIGN(body,read(file.path));inputs.push_back(std::move(body));}
  if (o.json) std::cout<<"[\n";
  else std::cout<<"| Fixture | Mode | Drafts | Sequences | Depth | Output tok/s | TTFT ms | Accepted/pass |\n"
      "| --- | --- | ---: | ---: | ---: | ---: | ---: | ---: |\n";
  bool first=true;
  for (const auto& config:configurations(o)) {
    ZERO_ASSIGN(engine,serve::load_engine(backend_options(o,config)));
    if (engine.context!=o.context) return failure("requested context exceeds model capacity");
    ZERO_ASSIGN(context,prefix(engine,o));
    for (size_t i=0;i<inputs.size();++i) {
      ZERO_ASSIGN(fixture,prepare(engine,o,o.files[i],inputs[i]));
      for (auto depth:o.depths) {
        const auto initial=std::span(context).first(depth);
        for (uint32_t r=0;r<o.warmups;++r) ZERO_CHECK(measure(engine,fixture,initial));
        std::vector<Sample> samples;
        for (uint32_t r=0;r<o.repetitions;++r) {
          ZERO_ASSIGN(sample,measure(engine,fixture,initial));
          samples.push_back(std::move(sample));
        }
        if (!first && o.json) std::cout<<",\n";
        first=false;
        report(std::cout,o,config,o.files[i],depth,samples);
        std::cout.flush();
        if (!std::cout) return failure("failed to write benchmark output",ErrorCode::io);
      }
    }
  }
  if (o.json) std::cout<<"\n]\n";
  return 0;
}
}

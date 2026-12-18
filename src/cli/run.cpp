// Qwen4 ChatML with thinking off, on Level Zero.
#include "runner/disk_cache.hpp"
#include "cli/run.hpp"
#include "cli/chat_session.hpp"
#include "cli/gbnf.hpp"
#include "cli/schema.hpp"
#include "core/dispatch_trace.hpp"
#include "core/startup_trace.hpp"
#include "core/loading_progress.hpp"
#include "cli/options.hpp"
#include "cli/fit.hpp"
#include "ze/kernels.hpp"
#include "runner/ze.hpp"
#include <iostream>

#include <filesystem>
#include <optional>
#include <system_error>

namespace zero {
namespace {
// The model's template with reasoning effort "off": a system line says so, and
// the answer starts after an empty think block.
Result<std::vector<uint32_t>> prompt(const Tokenizer& tokenizer, std::string_view user, bool first) {
  std::vector<uint32_t> ids;
  const auto special=[&](std::string_view piece)->Status {
    const auto id=tokenizer.special_id(piece);
    if (!id) return failure("tokenizer lacks "+std::string(piece));
    ids.push_back(uint32_t(*id));
    return {};
  };
  const auto text=[&](std::string_view value)->Status {
    ZERO_ASSIGN(encoded,tokenizer.encode(value));
    ids.insert(ids.end(),encoded.begin(),encoded.end());
    return {};
  };
  if (first) {
    ZERO_CHECK(special("<|im_start|>"));
    ZERO_CHECK(text("system\nReasoning effort is set to off."));
    ZERO_CHECK(special("<|im_end|>"));
    ZERO_CHECK(text("\n"));
  }
  ZERO_CHECK(special("<|im_start|>"));
  ZERO_CHECK(text("user\n"+std::string(user)));
  ZERO_CHECK(special("<|im_end|>"));
  ZERO_CHECK(text("\n"));
  ZERO_CHECK(special("<|im_start|>"));
  ZERO_CHECK(text("assistant\n"));
  ZERO_CHECK(special("<think>"));
  ZERO_CHECK(special("</think>"));
  return ids;
}

Status generate(const CliOptions& o) {
  std::optional<StartupTrace> trace;
  if (!o.trace.graph_dir.empty()) {
    std::error_code error;
    std::filesystem::create_directories(o.trace.graph_dir,error);
    if (error) return failure("--trace-graph: cannot create "+o.trace.graph_dir+": "+error.message(),ErrorCode::io);
  }
  if (o.trace.startup) trace.emplace();
  std::optional<StartupScope> loading_phase;
  loading_phase.emplace("Load");
  ZERO_ASSIGN(file,GgufFile::open(o.gguf));
  ZERO_ASSIGN(config,Qwen4Config::create(file));
  StartupScope opening("Open engram table");
  ZERO_ASSIGN(engram,Qwen4Engram::open(o.engram,config));
  opening.finish();
  ZERO_ASSIGN(tokenizer,Tokenizer::create(file));
  ZERO_ASSIGN(constraint,o.grammar_file.empty()?load_cli_schema(o.json_schema_file):load_cli_grammar(o.grammar_file,o.grammar_depth,&tokenizer));
  // Sparse attention keeps each token's cost bounded; the KV caches take -c positions.
  const uint32_t context=std::min(config.context,o.context);
  Qwen4ZeOptions gpu;
  gpu.positions=context;
  gpu.draft=o.draft;
  gpu.dflash2=o.drafter;
  gpu.drafts=o.drafts;
  gpu.ngram=o.ngram;
  gpu.nvfp4_kv=o.kv==KvCacheType::nvfp4;
  gpu.max_expert_cache=o.max_expert_cache;
  gpu.model_path=o.gguf;
  gpu.expert_cache_unpacked_path=o.expert_cache_unpacked_path;
  gpu.eviction_idle_seconds=o.eviction_idle_seconds;
  gpu.expert_cache_memory_reserve_mib=o.expert_cache_memory_reserve_mib;
  gpu.expert_cache_read_threads=o.expert_cache_read_threads;
  if (!o.cache_disk.empty()) {
    ZERO_ASSIGN(cache,DiskCache::create(o.cache_disk,uint64_t(o.cache_disk_mib)<<20));
    gpu.disk_cache=std::move(cache);
  }
  gpu.checkpoints={o.checkpoints,size_t(o.cache_ram_mib)<<20};
  LoadingBar loading(std::cerr,is_terminal(stderr));
  StartupScope creating("Create model");
  ZERO_ASSIGN(model,Qwen4Ze::create(file,engram,ze_kernel_directory(),gpu));
  ZERO_CHECK(model->set_filters(o.filters,&tokenizer));
  creating.finish();
  loading_phase.reset();
  if (trace) {
    ZERO_ASSIGN(report,trace->table());
    std::cerr<<report;
    if (!o.trace.graph_dir.empty()) {
      ZERO_ASSIGN(graph,trace->mermaid());
      ZERO_CHECK(write_graph(o.trace.graph_dir,"startup",graph));
    }
    trace.reset();
  }
  const char* drafter=!o.drafter.empty()?(o.ngram?"ngram+dflash2":"dflash2"):o.draft?(o.ngram?"ngram+mtp":"mtp"):"ngram";
  return converse({o.prompt,o.chat,o.draft||!o.drafter.empty()||o.ngram,o.max_tokens,o.temperature,o.top_p,o.seed,
                   o.penalties,{o.prompt_cache,o.prompt_cache_ro,o.prompt_cache_all,!o.cache_disk.empty()},drafter,
                   o.trace.prefill,o.trace.decode,o.trace.graph_dir,std::move(constraint),o.filters.enabled()},tokenizer,*model,prompt,
                  context);
}
}

static Status run_model(int argc,char** argv) {
  ZERO_ASSIGN(options,parse_cli(argc,argv));
  if (options.fit) {
    ZERO_ASSIGN(done,apply_memory_fit(options,1,{argv,size_t(argc)}));
    if (done) return {};
  }
  return generate(options);
}

int run_cli(int argc, char** argv) {
  const Status status=run_model(argc,argv);
  if (status) return 0;
  std::cerr<<"zero: "<<status.error().message<<'\n';
  return 1;
}
}

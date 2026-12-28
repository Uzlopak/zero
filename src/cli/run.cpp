// Qwen4 ChatML with thinking off, on Level Zero.
#include "runner/disk_cache.hpp"
#include "cli/run.hpp"
#include "cli/qwen4_prompt.hpp"
#include "cli/chat_session.hpp"
#include "cli/media_trace.hpp"
#include "cli/gbnf.hpp"
#include "cli/schema.hpp"
#include "core/dispatch_trace.hpp"
#include "core/startup_trace.hpp"
#include "core/loading_progress.hpp"
#include "cli/options.hpp"
#include "cli/fit.hpp"
#include "ze/kernels.hpp"
#include "runner/ze.hpp"
#include "model/projector.hpp"
#include "qwen-vl/image_format.hpp"
#include <fstream>
#include <iostream>

#include <filesystem>
#include <optional>
#include <system_error>

namespace zero {
namespace {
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
  std::shared_ptr<Projector> projector;
  std::vector<ImageBytes> images;
  if (!o.mmproj.empty()) {
    if (o.images.empty() || o.images.size()>max_images) return failure("--mmproj needs one to eight --image files");
    for (const auto& path:o.images) {
      std::ifstream in(path,std::ios::binary|std::ios::ate);
      const auto bytes=in.tellg();
      if (bytes<=0 || bytes>std::streamoff(max_image_bytes)) return failure("cannot read image or exceeds 16 MiB: "+path);
      auto& image=images.emplace_back(size_t(bytes));
      if (!in.seekg(0).read(reinterpret_cast<char*>(image.data()),bytes)) return failure("failed reading "+path,ErrorCode::io);
      ZERO_CHECK(vl::identify_image(image,{path,{}}));
    }
  }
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
  gpu.idle_core_slots=o.idle_core_slots;
  gpu.core_idle_seconds=o.core_idle_seconds;
  gpu.expert_cache_memory_reserve_mib=o.expert_cache_memory_reserve_mib;
  gpu.expert_cache_read_threads=o.expert_cache_read_threads;
  if (!o.cache_disk.empty()) {
    ZERO_ASSIGN(cache,DiskCache::create(o.cache_disk,uint64_t(o.cache_disk_mib)<<20,{},{.max_age=int64_t(o.cache_disk_days)*86400,.min_tokens=o.cache_disk_min_tokens}));
    gpu.disk_cache=std::move(cache);
  }
  gpu.checkpoints={o.checkpoints,size_t(o.cache_ram_mib)<<20};
  LoadingBar loading(std::cerr,is_terminal(stderr));
  StartupScope creating("Create model");
  ZERO_ASSIGN(model,Qwen4Ze::create(file,engram,ze_kernel_directory(),gpu));
  if (!o.mmproj.empty()) {
    StartupScope opening_projector("Load vision projector");
    ZERO_ASSIGN(loaded,Projector::open_device(o.mmproj,file,config,tokenizer,context,
                                              model->vision_context(),ze_kernel_directory()));
    projector=std::move(loaded);
  }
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
  const ChatPrompt encode=[&](const Tokenizer& tok,std::string_view user,bool first)->Result<std::vector<uint32_t>> {
    ZERO_ASSIGN(ids,qwen4_prompt(tok,user,first,first?images.size():0));
    if (!first || !projector) return ids;
    const std::vector<int32_t> input(ids.begin(),ids.end());
    std::optional<MediaTrace> vision;
    size_t before=0;
    if (o.trace.vision) {
      before=projector->counters().projections;
      vision.emplace();
    }
    const auto attach=[&](const VisionPrompt& plan)->Result<std::vector<uint32_t>> {
      ZERO_CHECK(model->set_vision(plan));
      if (vision) {
        const auto projections=projector->counters().projections-before;
        size_t rows=0;
        for (const auto& span:plan.identity.spans) rows+=size_t(span.width)*span.height;
        ZERO_CHECK(vision->finish("vision",rows,"token",o.trace.graph_dir,
            std::format("images={} | projected={} | cached or repeated={} | CPU decode and transfers included in wall time",
                        plan.identity.spans.size(),projections,plan.identity.spans.size()-projections)));
      }
      return std::vector<uint32_t>(plan.tokens.begin(),plan.tokens.end());
    };
    if (!o.chat) {
      ZERO_ASSIGN(lease,projector->prepare_lease(input,std::move(images)));
      return attach(*lease.prompt);
    }
    // A reset starts another first turn with the original attachments.
    ZERO_ASSIGN(plan,projector->prepare(input,images,true));
    return attach(plan);
  };
  return converse({o.prompt,o.chat,o.draft||!o.drafter.empty()||o.ngram,o.max_tokens,o.temperature,o.top_p,o.seed,
                   o.penalties,{o.prompt_cache,o.prompt_cache_ro,o.prompt_cache_all,!o.cache_disk.empty()},drafter,
                   o.trace.prefill,o.trace.decode,o.trace.graph_dir,std::move(constraint),o.filters.enabled(),
                   context_model_name(o.gguf)},tokenizer,*model,encode,
                  context);
}
}

static Status run_model(int argc,char** argv) {
  ZERO_ASSIGN(options,parse_cli(argc,argv));
  // A single prompt has no later conversation to resume; the server keeps conversation starts.
  if (options.start_prompt_cache) return failure("--start-prompt-cache is a zero serve option");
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

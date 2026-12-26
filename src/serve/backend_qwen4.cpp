#include "runner/disk_cache.hpp"
#include "serve/disk_browser.hpp"
#include "serve/backend_qwen4.hpp"

#include "ze/kernels.hpp"
#include "cli/options.hpp"
#include "model/config.hpp"
#include "model/engram.hpp"
#include "speculation/verify.hpp"
#include "runner/ze.hpp"
#include "serve/runner_model.hpp"

#include <algorithm>

namespace zero::serve {
static_assert(max_step_drafts+1==Qwen4ZeVerify::max_width);
namespace {
// What Qwen4Ze borrows, alive as long as the model.
struct Qwen4Files {
  std::shared_ptr<Files> files;
  Qwen4Engram engram;
};

// The Qwen4 command line over the flags the server collected; the prompt and model it requires are placeholders.
Result<CliOptions> qwen4_options(const std::vector<std::string>& given) {
  std::vector<const char*> argv{"zero", "--model", "-", "--prompt", "-"};
  for (const auto& text : given) argv.push_back(text.c_str());
  return parse_cli(int(argv.size()), argv.data());
}
}

Result<ServeEngine> load_qwen4(const BackendOptions& options, std::shared_ptr<Files> files) {
  ZERO_ASSIGN(parsed, qwen4_options(options.qwen4));
  ZERO_ASSIGN(config, Qwen4Config::create(files->file));
  ZERO_ASSIGN(engram, Qwen4Engram::open(parsed.engram, config));
  auto keep = std::make_shared<Qwen4Files>(Qwen4Files{files, std::move(engram)});

  ServeEngine engine;
  engine.context = serve_context(options.context, config.context);
  engine.vision=!parsed.mmproj.empty();
  Qwen4ZeOptions gpu;
  gpu.positions = engine.context;
  gpu.adaptive=options.synthetic_rates.empty();
  gpu.draft = parsed.draft;
  gpu.expert_activity = true;
  gpu.dflash2 = parsed.drafter;
  gpu.drafts = parsed.drafts;
  gpu.ngram = parsed.ngram;
  gpu.nvfp4_kv = parsed.kv == KvCacheType::nvfp4;
  gpu.max_expert_cache = parsed.max_expert_cache;
  gpu.model_path=options.gguf;
  gpu.expert_cache_unpacked_path=parsed.expert_cache_unpacked_path;
  gpu.eviction_idle_seconds = parsed.eviction_idle_seconds;
  gpu.idle_core_slots = parsed.idle_core_slots;
  gpu.core_idle_seconds = parsed.core_idle_seconds;
  gpu.expert_cache_memory_reserve_mib = parsed.expert_cache_memory_reserve_mib;
  gpu.expert_cache_read_threads = parsed.expert_cache_read_threads;
  gpu.remember_experts = true;
  if (!options.parallel||options.parallel>8) return failure("--parallel must be from 1 to 8");
  gpu.vision_server=engine.vision;
  gpu.paged_state=options.parallel>1;
  if (gpu.paged_state && gpu.nvfp4_kv && parsed.cache_disk.empty() && !engine.vision)
    gpu.share_kv=KvSharing::release_pages;
  gpu.checkpoint_metrics=std::make_shared<CheckpointMetrics>();
  engine.checkpoint_metrics=gpu.checkpoint_metrics;
  if (!parsed.cache_disk.empty()) {
    ZERO_ASSIGN(cache,DiskCache::create(parsed.cache_disk,uint64_t(parsed.cache_disk_mib)<<20,gpu.checkpoint_metrics,
                                        {.max_age=int64_t(parsed.cache_disk_days)*86400,
                                         .min_tokens=parsed.cache_disk_min_tokens}));
    gpu.disk_cache=std::move(cache);
  }
  if (!parsed.start_cache_dir.empty()) {
    ZERO_ASSIGN(cache,DiskCache::create(parsed.start_cache_dir,uint64_t(parsed.start_cache_mib)<<20,{},
                                        {int64_t(parsed.start_cache_days)*86400}));
    gpu.start_cache=std::move(cache);
  }
  gpu.checkpoints = {parsed.checkpoints, size_t(parsed.cache_ram_mib) << 20};
  const bool speculating = parsed.draft || !parsed.drafter.empty() || parsed.ngram;
  engine.cache = {options.prompt_cache, options.prompt_cache_all};
  engine.cache.start_prompt = parsed.start_prompt_cache;
  if (gpu.paged_state) engine.cache.growth_window=32;
  if (gpu.paged_state && !engine.vision && !speculating) engine.cache.contended_prefill=512;
  if (gpu.paged_state && !engine.vision && !speculating && options.prompt_cache.empty() &&
      !gpu.disk_cache && gpu.checkpoints.bytes && gpu.checkpoints.count>1) {
    engine.cache.parking=TurnParking::spare;
    // Arc 140T batched prefill calibration. Restore cost is measured per checkpoint.
    if (gpu.nvfp4_kv && !gpu.max_expert_cache) gpu.checkpoint_replay_ms=1000/653.63;
  }
  if (gpu.disk_cache || gpu.start_cache) engine.cache_browser=disk_browser(gpu.disk_cache,gpu.start_cache);
  ZERO_ASSIGN(runner, Qwen4Ze::create(files->file, keep->engram, ze_kernel_directory(), gpu));
  if (engine.vision) {
    ZERO_ASSIGN(projector,Projector::open_device(parsed.mmproj,files->file,config,*files->tokenizer,
                                                 engine.context,runner->vision_context(),ze_kernel_directory()));
    engine.projector=std::move(projector);
  }
  if (!options.synthetic_rates.empty()) ZERO_CHECK(runner->install_synthetic(options.synthetic_rates,options.synthetic_seed));
  engine.experts = runner->expert_activity();
  engine.expert_loads = runner->expert_load_metrics();
  engine.expert_cache_file=runner->expert_cache_file();
  engine.info = {{"architecture", "qwen4"}, {"kv", parsed.kv == KvCacheType::nvfp4 ? "nvfp4" : "f32"}, {"context", std::to_string(engine.context)},
                 {"draft", parsed.draft ? "mtp" : parsed.drafter.empty() ? "none" : "dflash2"}, {"ngram", std::to_string(parsed.ngram)},
                 {"draft_tokens", speculating ? std::to_string(parsed.drafts) : "0"}};
  engine.named_effort = true;  // its template takes xhigh, high, low or off
  for (uint32_t slot=1;slot<options.parallel;++slot) {
    ZERO_ASSIGN(sequence,runner->new_sequence());
    if (!options.synthetic_rates.empty()) ZERO_CHECK(sequence->install_synthetic(options.synthetic_rates,options.synthetic_seed+slot));
    engine.sequences.push_back(std::make_unique<RunnerModel<Qwen4Ze>>(keep,std::move(sequence),step_drafts(parsed),&*files->tokenizer));
  }
  engine.info["sequences"]=std::to_string(options.parallel);
  engine.info["checkpoint_eviction"]=gpu.checkpoint_replay_ms?"saved":"lru";
  engine.info["max_expert_cache_slots_per_layer"]=std::to_string(parsed.max_expert_cache);
  engine.info["eviction_idle_seconds"]=std::to_string(parsed.eviction_idle_seconds);
  engine.info["expert_cache_memory_reserve_mib"]=std::to_string(parsed.expert_cache_memory_reserve_mib);
  engine.info["expert_cache_read_threads"]=std::to_string(parsed.expert_cache_read_threads);
  // Last, so that the experts take only the memory nothing else here needs.
  ZERO_CHECK(runner->restore_experts());
  engine.model = std::make_unique<RunnerModel<Qwen4Ze>>(keep, std::move(runner), step_drafts(parsed), &*files->tokenizer);
  ZERO_CHECK(configure_chatml(engine, files));
  return engine;
}
}

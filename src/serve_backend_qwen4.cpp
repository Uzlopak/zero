#include "serve_backend_qwen4.hpp"

#include "draft_length.hpp"
#include "qwen35_ze.hpp"
#include "qwen4_cli_options.hpp"
#include "qwen4_config.hpp"
#include "qwen4_engram.hpp"
#include "qwen4_ze.hpp"
#include "serve_runner_model.hpp"

#include <algorithm>

namespace zero::serve {
namespace {
// What Qwen4Ze borrows, alive as long as the model.
struct Qwen4Files {
  std::shared_ptr<Files> files;
  Qwen4Engram engram;
};

// The Qwen4 command line over the flags the server collected; the prompt and model it requires are placeholders.
Result<Qwen4CliOptions> qwen4_options(const std::vector<std::string>& given) {
  std::vector<const char*> argv{"zero", "--model", "-", "--prompt", "-"};
  for (const auto& text : given) argv.push_back(text.c_str());
  return parse_qwen4_cli(int(argv.size()), argv.data());
}
}

Result<ServeEngine> load_qwen4(const BackendOptions& options, std::shared_ptr<Files> files) {
  if (options.exact) return failure("--exact applies to Qwen3.5 models");
  if (options.backend == "vulkan") return failure("Qwen4 runs on Level Zero only");
  ZERO_ASSIGN(parsed, qwen4_options(options.qwen4));
  if (!options.prompt_cache.empty() && parsed.draft) return failure("--prompt-cache does not work with --draft (the MTP block)");
  ZERO_ASSIGN(config, Qwen4Config::create(files->file));
  ZERO_ASSIGN(engram, Qwen4Engram::open(parsed.engram, config));
  auto keep = std::make_shared<Qwen4Files>(Qwen4Files{files, std::move(engram)});

  ServeEngine engine;
  engine.context = std::min(config.context, options.context ? options.context : Qwen4Ze::default_positions);
  Qwen4ZeOptions gpu;
  gpu.positions = engine.context;
  gpu.draft = parsed.draft;
  gpu.dflash2 = parsed.drafter;
  gpu.drafts = parsed.drafts;
  gpu.ngram = parsed.ngram;
  gpu.nvfp4_kv = parsed.kv == KvCacheType::nvfp4;
  ZERO_ASSIGN(runner, Qwen4Ze::create(files->file, keep->engram, qwen35_ze_kernel_directory(), gpu));
  const bool speculating = parsed.draft || !parsed.drafter.empty() || parsed.ngram;
  engine.cache = {options.prompt_cache, options.prompt_cache_all};
  engine.info = {{"architecture", "qwen4"}, {"kv", parsed.kv == KvCacheType::nvfp4 ? "nvfp4" : "f32"}, {"context", std::to_string(engine.context)},
                 {"draft", parsed.draft ? "mtp" : parsed.drafter.empty() ? "none" : "dflash2"}, {"ngram", std::to_string(parsed.ngram)},
                 {"draft_tokens", speculating ? std::to_string(parsed.drafts) : "0"}};
  engine.named_effort = true;  // its template takes xhigh, high, low or off
  engine.model = std::make_unique<RunnerModel<Qwen4Ze>>(keep, std::move(runner), speculating ? parsed.drafts : 0u);
  ZERO_CHECK(configure_chatml(engine, files));
  return engine;
}
}

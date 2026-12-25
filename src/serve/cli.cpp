// OpenAI-compatible server over one loaded model.
#include "cli/cli.hpp"
#include "cli/expert_options.hpp"
#include "cli/fit.hpp"
#include "cli/penalty_help.hpp"
#include "serve/stop_server.hpp"
#include "serve/slot_control.hpp"
#include "core/penalties.hpp"
#include "core/kv_cache_type.hpp"
#include "core/loading_progress.hpp"
#include "core/memory.hpp"
#include "core/dispatch_trace.hpp"
#include "core/startup_trace.hpp"
#include "serve/backend.hpp"
#include "serve/cli.hpp"
#include "serve/dashboard.hpp"
#include "serve/fake.hpp"
#include "serve/http.hpp"
#include "serve/idle.hpp"
#include "serve/image_server.hpp"
#include "serve/api_keys.hpp"
#include "source_identity.hpp"
#include "ze/context.hpp"
#include "core/terminal.hpp"

#include <algorithm>
#include <chrono>
#include <cmath>
#include <cstdlib>
#include <ctime>
#include <filesystem>
#include <format>
#include <iostream>
#include <optional>
#include <thread>

namespace {
using namespace zero;
using namespace zero::serve;

constexpr std::string_view usage =
    "usage: zero serve (-m FILE | --fake) [--host ADDRESS] [--port N] [-c N] [--parallel N] [--draft-budget N] [--alias NAME]\n"
    "       [--api-key KEY] [--temp T] [--top-p P] [--top-k N] [--min-p P] [-n N] [--think] [--ignore-unsupported] [--constrain-tools] [--draft [--spec-draft-n-max N]]\n"
    "       --ple FILE [--expert-cache-max-slots N] [--expert-cache-idle-timeout SEC]\n"
    "       [--expert-cache-idle-core N] [--expert-cache-core-idle-timeout SEC]\n"
    "       [--expert-cache-memory-reserve-mib N] [--expert-cache-read-threads N]\n"
    "       [--model-draft DIR] [--spec-type LIST] [--spec-ngram-size-n N] [-ctk TYPE] [-ctv TYPE]\n"
    "       [--prompt-cache FILE [--prompt-cache-all]]\n"
    "       [--preset FILE NAME] [--fit] [--fit-target MIB] [--fit-dry-run]\n"
    "       [--typical P] [--xtc-probability P] [--xtc-threshold P] [--samplers LIST]\n"
    "       [--dry-multiplier N] [--dry-base N] [--dry-allowed-length N] [--dry-penalty-last-n N] [--dry-sequence-breaker STR]\n"
    "       [--slot-save-path DIR] (requires an API key)\n"
    "       [--api-key-file FILE] [--sleep-idle-seconds N]\n"
    "       [--reasoning-budget N]  limit thinking tokens when enabled (-1 unrestricted, 0 closes immediately)\n"
    "       [--mcp-origin ORIGIN]  allow a browser MCP destination such as https://tools.example (repeatable)\n"
    "       [--cache-disk DIR [--cache-disk-max-size MIB] [--cache-disk-max-age DAYS] [--cache-disk-min-tokens N]]  private cache, 8192 MiB, 30 days, 1000 tokens\n"
    "       [--start-prompt-cache [--start-cache-dir DIR [--start-cache-max-size MIB] [--start-cache-max-age DAYS]]]  keep conversation starts, 2048 MiB, 30 days\n"
    "       [--cache-ram MIB] [--ctx-checkpoints N] [--trace startup [--trace-graph DIR]]\n"
    "  --diffusion-model FILE --llm FILE --vae FILE [--mmproj FILE] [--port N]  serve Qwen-Image instead: a page and /v1/images/generations;\n"
    "                                  repeat --diffusion-model to choose on the page; --mmproj lets it change uploaded pictures\n"
    "                                  with --model as well: chat at / and pictures at /image, --image-mmproj for the pictures;\n"
    "                                  without memory for both, Qwen4 is unloaded for an image and reloaded for the next message\n"
    "  --no-stats                      keep plain log lines instead of the full-screen statistics view\n"
    "  --ple FILE                      Qwen4 engram table in Q8_0 or BF16 format\n"
    "  --asr-model DIR                 enable Qwen3-ASR WAV transcription and chat input_audio\n"
    "  --mmproj FILE                   enable image_url data URLs with a Qwen4 vision projector\n"
    "  --expert-cache-max-slots N       share up to N cached experts per layer across slots (auto-detect MODEL.experts/, default 0 keeps all resident)\n"
    "  --expert-cache-unpacked-path DIR  reuse packed experts or create them in a new or empty directory\n"
    "  --expert-cache-idle-timeout SEC  evict cached experts after SEC seconds of inactivity (default 300, 0 disables idle eviction)\n"
    "  --expert-cache-idle-core N  keep the N most used experts per layer at the idle timeout (default 0)\n"
    "  --expert-cache-core-idle-timeout SEC  release the idle core after SEC seconds (default 3600)\n"
    "  --expert-cache-memory-reserve-mib N  target available memory in MiB (default 2048, 0 disables pressure eviction)\n"
    "  --expert-cache-read-threads N  disk reader threads (1 to 768, default 16)\n";

// The flags that only Qwen4 models take; the loader reads them with the Qwen4 command-line parser.
bool qwen4_flag(std::string_view flag) {
  return flag == "--ple" || flag == "--mmproj" || flag == "--model-draft" || flag == "--spec-type" || flag == "--spec-ngram-size-n" ||
         is_expert_cache_flag(flag) || flag == "--cache-ram" || flag == "--cache-disk" || flag == "--cache-disk-max-size" ||
         flag == "--cache-disk-max-age" || flag == "--cache-disk-min-tokens" || flag == "--start-cache-max-age" ||
         flag == "--start-cache-dir" || flag == "--start-cache-max-size" ||
         flag == "--ctx-checkpoints" || is_kv_cache_type_flag(flag);
}

struct Options {
  BackendOptions backend;
  ApiOptions api;
  McpOrigins mcp_origins;
  std::string host = "127.0.0.1", alias;
  uint16_t port = 8080;
  uint32_t idle_seconds=0;
  bool fake = false, fit = false, stats = true;
  bool trace_startup = false;
  std::string trace_graph,slot_path,asr_model;
  ImageFiles images;  // with a diffusion model: Qwen-Image beside the chat
};

Result<Options> parse(int argc, char** argv) {
  Options options;
  PenaltyFlags penalties;
  for (int i = 1; i < argc; ++i) {
    const std::string_view flag = argv[i];
    if (flag == "--fake") { options.fake = true; continue; }
    if (flag == "--no-stats") { options.stats = false; continue; }
    if (flag=="--fit" || flag=="--fit-dry-run" || flag=="--fit-target") {
      options.fit=true;
      options.backend.qwen4.emplace_back(flag);
      if (flag=="--fit-target") {
        if (++i==argc) return failure("--fit-target needs a reserve in MiB");
        options.backend.qwen4.emplace_back(argv[i]);
      }
      continue;
    }
    if (flag == "--ignore-unsupported") { options.api.ignore_unsupported = true; continue; }
    if (flag == "--constrain-tools") { options.api.constrain_tools = true; continue; }
    if (flag == "--think") { options.api.thinking = true; continue; }
    if (flag == "--prompt-cache-all") { options.backend.prompt_cache_all = true; continue; }
    if (flag == "--draft" || flag == "--start-prompt-cache") { options.backend.qwen4.emplace_back(flag); continue; }
    if (i + 1 == argc) return failure(std::string(flag) + " needs a value\n" + std::string(usage) + penalty_help);
    const std::string_view value = argv[++i];
    if (options.images.set(flag,value)) continue;
    if (flag == "--model") options.backend.gguf = value;
    else if (flag=="--asr-model") {
      if (value.empty() || !options.asr_model.empty()) return failure("expected one --asr-model DIR");
      options.asr_model=value;
    }
    else if (flag=="--reasoning-budget") {
      ZERO_ASSIGN(n,parse_number<int64_t>(value,flag));
      if (n < -1 || n > UINT32_MAX) return failure("invalid reasoning budget");
      options.api.sampling.reasoning_budget=n;
    }
    else if (is_advanced_flag(flag)) { ZERO_CHECK(set_advanced_flag(options.api.sampling.filters.advanced,flag,value)); }
    else if (flag=="--slot-save-path") {
      if (value.empty() || !options.slot_path.empty()) return failure("expected one --slot-save-path DIR");
      options.slot_path=value;
    }
    else if (is_penalty_flag(flag)) {
      ZERO_CHECK(penalties.set(options.api.sampling.penalties, flag, value));
    }
    else if (qwen4_flag(flag)) options.backend.qwen4.insert(options.backend.qwen4.end(), {std::string(flag), std::string(value)});
    else if (flag == "--prompt-cache") options.backend.prompt_cache = value;
    else if (flag == "--parallel") {
      ZERO_ASSIGN(n,parse_number<uint32_t>(value,"--parallel"));
      if (!n||n>8) return failure("--parallel must be from 1 to 8");
      options.backend.parallel=n;
    }
    else if (flag == "--draft-budget") {
      ZERO_ASSIGN(n,parse_number<uint32_t>(value,"--draft-budget"));
      if (n>8) return failure("--draft-budget must be from 0 to 8");
      options.api.draft_budget=n;
    }
    else if (flag == "--trace") {
      if (value != "startup") return failure("--trace takes startup");
      options.trace_startup = true;
    }
    else if (flag == "--trace-graph") options.trace_graph = value;
    else if (flag == "--host") options.host = value;
    else if (flag == "--alias") options.alias = value;
    else if (flag == "--api-key") options.api.api_key = value;
    else if (flag=="--api-key-file") {
      if (!options.api.api_keys.empty()) return failure("duplicate --api-key-file");
      ZERO_ASSIGN(keys,read_api_keys(std::string(value)));
      options.api.api_keys=std::move(keys);
    }
    else if (flag=="--sleep-idle-seconds") {
      ZERO_ASSIGN(seconds,parse_number<int64_t>(value,flag));
      if (seconds < -1 || seconds > UINT32_MAX) return failure("invalid idle timeout");
      options.idle_seconds=seconds>0?uint32_t(seconds):0;
    }
    else if (flag == "--mcp-origin") {
#ifdef ZERO_WEB_UI
      ZERO_CHECK(options.mcp_origins.add(value));
#else
      return failure("--mcp-origin requires an embedded web UI");
#endif
    }
    else if (flag == "--spec-draft-n-max") {
      options.backend.qwen4.insert(options.backend.qwen4.end(), {std::string(flag), std::string(value)});
    }
    else if (flag == "--port") {
      ZERO_ASSIGN(port, parse_number<uint16_t>(value, "--port"));
      options.port = port;
    } else if (flag == "--ctx-size") {
      ZERO_ASSIGN(context, parse_number<uint32_t>(value, "--ctx-size"));
      options.backend.context = context;
    } else if (flag == "--predict") {
      ZERO_ASSIGN(limit, parse_number<uint32_t>(value, "--predict"));
      options.api.sampling.max_tokens = limit;
    } else if (flag == "--temp") {
      ZERO_ASSIGN(temperature, parse_number<double>(value, "--temp"));
      if (!(temperature >= 0 && temperature <= 2)) return failure(std::format("--temp must be from 0 to 2: {}", temperature));
      options.api.sampling.temperature = temperature;
    } else if (flag=="--top-k") {
      ZERO_ASSIGN(k,parse_number<uint32_t>(value,flag));
      options.api.sampling.filters.top_k=k;
    } else if (flag=="--min-p") {
      ZERO_ASSIGN(p,parse_number<double>(value,flag));
      if (!(p>=0 && p<=1)) return failure("--min-p must be between 0 and 1");
      options.api.sampling.filters.min_p=p;
    } else if (flag == "--top-p") {
      ZERO_ASSIGN(top_p, parse_number<double>(value, "--top-p"));
      if (!(top_p > 0 && top_p <= 1)) return failure(std::format("--top-p must be in (0, 1]: {}", top_p));
      options.api.sampling.top_p = top_p;
    } else return failure("unknown option " + std::string(flag) + "\n" + std::string(usage) + penalty_help);
  }
  options.api.image_page = !options.images.diffusion.empty();
  if (options.api.image_page) ZERO_CHECK(options.images.check());
  else if (!options.images.llm.empty() || !options.images.vae.empty() || !options.images.mmproj.empty())
    return failure("--llm, --vae and --image-mmproj need --diffusion-model");
  if (options.fake == !options.backend.gguf.empty()) return failure(std::string(usage) + penalty_help);
  if (options.fake && std::ranges::find(options.backend.qwen4,"--mmproj")!=options.backend.qwen4.end())
    return failure("--mmproj requires a Qwen4 model");
  if (options.fake && options.fit) return failure("--fit requires a Qwen4 model");
  if (!options.trace_graph.empty() && !options.trace_startup) return failure("--trace-graph needs --trace startup");
  if (options.backend.prompt_cache_all && options.backend.prompt_cache.empty())
    return failure("--prompt-cache-all needs --prompt-cache FILE");
  if (options.host == "[::1]") options.host = "::1";
  options.api.local_only = options.host == "127.0.0.1" || options.host == "::1" || options.host == "localhost";
  if (!options.api.local_only && options.api.api_key.empty() && options.api.api_keys.empty())
    return failure("--api-key or --api-key-file is required to listen beyond this computer");
  if (!options.slot_path.empty() && options.api.api_key.empty() && options.api.api_keys.empty())
    return failure("--slot-save-path requires --api-key or --api-key-file");
  ZERO_CHECK(options.api.sampling.filters.advanced.validate());
  return options;
}

[[nodiscard]] Result<ServeEngine> load(const Options& options) {
  ServeEngine engine;
  if (options.fake) engine = fake_engine(options.backend.context ? options.backend.context : 8192,options.backend.parallel);
  else {
    std::optional<StartupTrace> trace;
    if (options.trace_startup) trace.emplace();
    std::optional<StartupScope> loading_phase;
    loading_phase.emplace("Load");
    LoadingBar loading(std::cerr, is_terminal(stderr));
    ZERO_ASSIGN(loaded, load_engine(options.backend));
    engine = std::move(loaded);
    loading_phase.reset();
    if (trace) {
      ZERO_ASSIGN(report, trace->table());
      std::cerr << report;
      if (!options.trace_graph.empty()) {
        std::error_code error;
        std::filesystem::create_directories(options.trace_graph, error);
        if (error) return failure("--trace-graph: cannot create " + options.trace_graph + ": " + error.message(), ErrorCode::io);
        ZERO_ASSIGN(graph, trace->mermaid());
        ZERO_CHECK(write_graph(options.trace_graph, "startup", graph));
      }
      trace.reset();
    }
    const auto name = options.backend.gguf.substr(options.backend.gguf.find_last_of("/\\") + 1);
    engine.model_id = name.substr(0, name.rfind(".gguf"));
  }
  if (!options.asr_model.empty()) {
    ZERO_ASSIGN(asr_model, asr::Transcriber::load(options.asr_model));
    engine.asr_pairs = true;
    engine.transcribe = [model=std::make_shared<asr::Transcriber>(std::move(asr_model))](
        const AudioUpload& input, const std::function<bool()>& cancelled) {
      return model->transcribe(input.pcm, input.language, input.prompt, 1024, {}, cancelled);
    };
  }
  if (!options.alias.empty()) engine.model_id = options.alias;
  engine.info["commit"] = ZERO_SOURCE_REVISION;
  engine.info["tree"] = ZERO_SOURCE_TREE;
  return engine;
}

// What the cache tab asked for, on the row as the server lists it now.
template<class Api>
void perform(Api& api,Dashboard& dashboard,const CacheAction& action) {
  const auto listing=api.cache_listing();
  std::string failed;
  bool found=false;
  for (const auto& row:listing.rows) {
    if (action.kind!=CacheAction::Kind::remove_all && row.key()!=action.row) continue;
    found=true;
    if (action.kind==CacheAction::Kind::preview) return dashboard.preview(api.cache_preview(row));
    if (auto removed=api.cache_remove(row);!removed) failed=removed.error().message;
  }
  dashboard.message(!found?"that conversation is no longer in the cache":failed);
}

template<class Api>
[[nodiscard]] Status serve(Api& api,const Options& options,std::string_view model,uint32_t context,
                           const std::string& loaded) {
#ifdef ZERO_WEB_UI
  const AssetHandler assets{serve_asset,options.mcp_origins};
#else
  const AssetHandler assets{};
#endif
  ZERO_ASSIGN(server, HttpServer::start(api, options.host, options.port, assets));
  catch_stop_signals();
  // Where a browser on this computer finds the server: a wildcard address is not one to visit.
  const std::string reachable = options.host == "0.0.0.0" || options.host == "::" ? "localhost"
      : options.host.contains(':') ? "[" + options.host + "]" : options.host;
  const auto base = std::format("http://{}:{}", reachable, server->port());
#ifdef ZERO_WEB_UI
  const std::string links = std::format("chat {0}/   {1}statistics {0}/console   API {0}/v1", base,
                                        options.images.diffusion.empty() ? "" : "images " + base + "/image   ");
#else
  const std::string links = std::format("API {}/v1", base);
#endif
  {
    // Only a terminal in the foreground can redraw; a log file or a pipe keeps the plain lines.
    std::optional<Dashboard> dashboard;
    std::optional<KeyInput> keys;
    if (options.stats && terminal_size(stderr) && in_foreground(stderr)) {
      const char* no_color = std::getenv("NO_COLOR");
      const bool color = !no_color || !*no_color;
      keys.emplace();
      dashboard.emplace(std::cerr, [color, links, typed = keys->active()] {
        const auto size = terminal_size(stderr).value_or(TerminalSize{80, 24});
        View view{size.columns, size.rows, color};
        view.links = links;
        view.keys = typed;
        return view;
      });
      if (!keys->active()) std::cerr << "keys and mouse are unavailable: stdin is not a terminal that can be set up" << std::endl;
    }
    // Written after the view opens, so the address shows in its log.
    std::cerr << "serving " << model << " (context " << context << ") on http://" << options.host << ':'
              << server->port() << "/v1" << std::endl;
#ifdef ZERO_WEB_UI
    std::cerr << "chat       " << base << "/\nstatistics " << base << "/console" << std::endl;
#endif
    if (!options.images.diffusion.empty()) std::cerr << "images     " << base << "/image" << std::endl;
    options.api.log(loaded);
    auto next = std::chrono::steady_clock::now();
    while (!stop_requested() && ze_usable()) {
      if (!dashboard) {
        std::this_thread::sleep_for(std::chrono::milliseconds(100));
        continue;
      }
      if (std::chrono::steady_clock::now() >= next && in_foreground(stderr)) {
        auto sample = api.overview();
        if (dashboard->tab() == Tab::cache) sample.cache = api.cache_listing();
        dashboard->show(std::move(sample));
        next = std::chrono::steady_clock::now() + std::chrono::seconds(1);
      }
      const Tab before = dashboard->tab();
      dashboard->input(keys->read(100));
      if (const auto action = dashboard->take_action()) {
        perform(api, *dashboard, *action);
        next = std::chrono::steady_clock::now();
      }
      // The listing is read at once when its tab opens.
      if (dashboard->tab() == Tab::cache && before != Tab::cache) next = std::chrono::steady_clock::now();
    }
  }
  return stop_server(api, std::move(server), ze_usable());
}

Status run(Options& options,std::span<const char* const> original) {
  if (options.fit) {
    auto& backend=options.backend;
    std::vector<const char*> args{"zero","--model",backend.gguf.c_str()};
    for (const auto& value:backend.qwen4) args.push_back(value.c_str());
    ZERO_ASSIGN(parsed,parse_cli(int(args.size()),args.data()));
    parsed.context=backend.context?backend.context:default_serve_context;
    ZERO_ASSIGN(done,apply_memory_fit(parsed,backend.parallel,original));
    if (done) return {};
    if (!parsed.expert_slots_explicit)
      backend.qwen4.insert(backend.qwen4.end(),{"--expert-cache-max-slots",std::to_string(parsed.max_expert_cache)});
    if (!parsed.explicit_reserve_mib)
      backend.qwen4.insert(backend.qwen4.end(),{"--expert-cache-memory-reserve-mib",std::to_string(parsed.expert_cache_memory_reserve_mib)});
  }
  if (!options.slot_path.empty()) {
    ZERO_ASSIGN(directory,SlotDirectory::create(options.slot_path));
    options.api.slot_directory=std::move(directory);
  }
  options.api.log = [](std::string_view line) {
    const auto now = std::chrono::floor<std::chrono::seconds>(std::chrono::system_clock::now());
    std::time_t seconds = std::chrono::system_clock::to_time_t(now);
    std::tm local{};
    char clock[9]{};
    if (localtime_r(&seconds, &local)) std::strftime(clock, sizeof clock, "%H:%M:%S", &local);
    // One write per line, so lines from different requests stay whole.
    std::cerr << std::format("{} {}\n", clock, line);
  };
  const auto loading = std::chrono::steady_clock::now();
  ZERO_ASSIGN(engine,load(options));
  std::string loaded = std::format("model ready in {:.1f} s, {} sequence(s)",
      std::chrono::duration<double>(std::chrono::steady_clock::now() - loading).count(), engine.sequences.size() + 1);
  for (const auto* key : {"architecture", "kv", "draft", "ngram"})
    if (const auto found = engine.info.find(key); found != engine.info.end()) loaded += std::format(", {} {}", key, found->second);
  const auto model=engine.model_id;
  const auto context=engine.context;
  auto initial=std::make_unique<ServeApi>(std::move(engine),options.api);
  if (!options.idle_seconds && options.images.diffusion.empty()) return serve(*initial,options,model,context,loaded);
  IdleServer idle(std::move(initial),[&]()->Result<std::unique_ptr<ServeApi>> {
    ZERO_ASSIGN(reloaded,load(options));
    return std::make_unique<ServeApi>(std::move(reloaded),options.api);
  },std::chrono::seconds(options.idle_seconds));
  if (options.images.diffusion.empty()) return serve(idle,options,model,context,loaded);
  // One GPU and rarely room for both: an image waits for running replies, and the chat model makes way if it must.
  ImageService images(options.images,[&](uint64_t need,const ImageApi::Progress& progress,const std::function<Status()>& work) {
    return idle.exclusive([&] {return progress("waiting for the chat",0,0);},[&] {
      const auto available=available_memory();
      return available && *available>=need;
    },work);
  });
  images.api().beside_chat(options.api.local_only);
  idle.attach([&](const HttpCall& call,Responder& out) {
    if (!images.api().takes(call.path)) return false;
    if (call.path!="/image" && !idle.authorized(call))
      out.send(401,"application/json",R"({"error":{"message":"missing or wrong API key","code":"invalid_api_key"}})");
    else images.api().handle(call,out);
    return true;
  });
  return serve(idle,options,model,context,loaded);
}
}

int zero::run_serve_cli(int argc, char** argv, const char* executable) {
  if (argc == 2 && (std::string_view(argv[1]) == "--help" || std::string_view(argv[1]) == "-h")) {
    std::cout << usage << penalty_help;
    return 0;
  }
  // Qwen-Image without a chat model gets its own server.
  const auto given = [&](std::string_view flag) {
    return std::any_of(argv + 1, argv + argc, [&](const char* word) { return word == flag; });
  };
  if (given("--diffusion-model") && !given("--model") && !given("-m") && !given("--fake")) {
    const auto result = run_image_server(argc, argv);
    if (result) return *result;
    std::cerr << "zero serve: " << result.error().message << '\n';
    return 1;
  }
  zero::CliArguments arguments(argc, argv);
  auto options = parse(argc, arguments.argv());
  if (!options) {
    std::cerr << "zero serve: " << options.error().message << '\n';
    return 2;
  }
  std::vector<const char*> original{executable};
  original.insert(original.end(),arguments.argv(),arguments.argv()+argc);
  const auto status = run(*options,original);
  if (!status) {
    std::cerr << "zero serve: " << status.error().message << '\n';
    return 1;
  }
  return 0;
}

// OpenAI-compatible server over one loaded model.
#include "cli/cli.hpp"
#include "cli/expert_options.hpp"
#include "cli/penalty_help.hpp"
#include "core/penalties.hpp"
#include "core/kv_cache_type.hpp"
#include "core/loading_progress.hpp"
#include "core/dispatch_trace.hpp"
#include "core/startup_trace.hpp"
#include "serve/backend.hpp"
#include "serve/cli.hpp"
#include "serve/fake.hpp"
#include "serve/http.hpp"
#include "source_identity.hpp"
#include "core/terminal.hpp"

#include <chrono>
#include <cmath>
#include <csignal>
#include <filesystem>
#include <format>
#include <iostream>
#include <optional>
#include <thread>

namespace {
using namespace zero;
using namespace zero::serve;

volatile std::sig_atomic_t stop_requested = 0;
void request_stop(int) { stop_requested = 1; }

constexpr std::string_view usage =
    "usage: zero serve (-m FILE | --fake) [--host ADDRESS] [--port N] [-c N] [--parallel N] [--draft-budget N] [--expert-activity] [--alias NAME]\n"
    "       [--api-key KEY] [--temp T] [--top-p P] [-n N] [--think] [--ignore-unsupported] [--constrain-tools] [--draft [--spec-draft-n-max N]]\n"
    "       --ple FILE [--expert-cache-max-slots N] [--expert-cache-idle-timeout SEC]\n"
    "       [--expert-cache-memory-reserve-mib N] [--expert-cache-read-threads N]\n"
    "       [--model-draft DIR] [--spec-type LIST] [--spec-ngram-size-n N] [-ctk TYPE] [-ctv TYPE]\n"
    "       [--prompt-cache FILE [--prompt-cache-all]]\n"
    "       [--mcp-origin ORIGIN]  allow a browser MCP destination such as https://tools.example (repeatable)\n"
    "       [--cache-ram MIB] [--ctx-checkpoints N] [--trace startup [--trace-graph DIR]]\n"
    "  --ple FILE                      Qwen4 engram table in Q8_0 or BF16 format\n"
    "  --expert-cache-max-slots N       cache up to N experts per layer with --parallel 1 (auto-detect MODEL.experts/, default 0 keeps all resident)\n"
    "  --expert-cache-unpacked-path DIR  reuse packed experts or create them in a new or empty directory\n"
    "  --expert-cache-idle-timeout SEC  evict cached experts after SEC seconds of inactivity (default 300, 0 disables idle eviction)\n"
    "  --expert-cache-memory-reserve-mib N  target available memory in MiB (default 2048, 0 disables pressure eviction)\n"
    "  --expert-cache-read-threads N  disk reader threads (1 to 768, default 16)\n";

// The flags that only Qwen4 models take; the loader reads them with the Qwen4 command-line parser.
bool qwen4_flag(std::string_view flag) {
  return flag == "--ple" || flag == "--model-draft" || flag == "--spec-type" || flag == "--spec-ngram-size-n" ||
         is_expert_cache_flag(flag) || flag == "--cache-ram" ||
         flag == "--ctx-checkpoints" || is_kv_cache_type_flag(flag);
}

struct Options {
  BackendOptions backend;
  ApiOptions api;
  McpOrigins mcp_origins;
  std::string host = "127.0.0.1", alias;
  uint16_t port = 8080;
  bool fake = false;
  bool trace_startup = false;
  std::string trace_graph;
};

Result<Options> parse(int argc, char** argv) {
  Options options;
  PenaltyFlags penalties;
  for (int i = 1; i < argc; ++i) {
    const std::string_view flag = argv[i];
    if (flag == "--fake") { options.fake = true; continue; }
    if (flag == "--expert-activity") { options.backend.expert_activity = true; continue; }
    if (flag == "--ignore-unsupported") { options.api.ignore_unsupported = true; continue; }
    if (flag == "--constrain-tools") { options.api.constrain_tools = true; continue; }
    if (flag == "--think") { options.api.thinking = true; continue; }
    if (flag == "--prompt-cache-all") { options.backend.prompt_cache_all = true; continue; }
    if (flag == "--draft") { options.backend.qwen4.emplace_back(flag); continue; }
    if (i + 1 == argc) return failure(std::string(flag) + " needs a value\n" + std::string(usage) + penalty_help);
    const std::string_view value = argv[++i];
    if (flag == "--model") options.backend.gguf = value;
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
    } else if (flag == "--top-p") {
      ZERO_ASSIGN(top_p, parse_number<double>(value, "--top-p"));
      if (!(top_p > 0 && top_p <= 1)) return failure(std::format("--top-p must be in (0, 1]: {}", top_p));
      options.api.sampling.top_p = top_p;
    } else return failure("unknown option " + std::string(flag) + "\n" + std::string(usage) + penalty_help);
  }
  if (options.fake == !options.backend.gguf.empty()) return failure(std::string(usage) + penalty_help);
  if (options.fake && options.backend.expert_activity) return failure("--expert-activity requires a Qwen4 model");
  if (!options.trace_graph.empty() && !options.trace_startup) return failure("--trace-graph needs --trace startup");
  if (options.backend.prompt_cache_all && options.backend.prompt_cache.empty())
    return failure("--prompt-cache-all needs --prompt-cache FILE");
  if (options.host == "[::1]") options.host = "::1";
  options.api.local_only = options.host == "127.0.0.1" || options.host == "::1" || options.host == "localhost";
  if (!options.api.local_only && options.api.api_key.empty())
    return failure("--api-key is required to listen beyond this computer");
  return options;
}

Status run(const Options& options) {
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
  if (!options.alias.empty()) engine.model_id = options.alias;
  engine.info["commit"] = ZERO_SOURCE_REVISION;
  engine.info["tree"] = ZERO_SOURCE_TREE;
  const auto model = engine.model_id;
  const auto context = engine.context;
  ServeApi api(std::move(engine), options.api);
#ifdef ZERO_WEB_UI
  const AssetHandler assets{serve_asset,options.mcp_origins};
#else
  const AssetHandler assets{};
#endif
  ZERO_ASSIGN(server, HttpServer::start(api, options.host, options.port, assets));
  std::signal(SIGINT, request_stop);
  std::signal(SIGTERM, request_stop);
  std::cerr << "serving " << model << " (context " << context << ") on http://" << options.host << ':'
            << server->port() << "/v1" << std::endl;
  while (!stop_requested) std::this_thread::sleep_for(std::chrono::milliseconds(100));
  // Replies in progress end first; destroying the server joins their threads.
  api.cancel();
  if (const Status saved = api.save_cache(); !saved) std::cerr << "prompt cache: not saved: " << saved.error().message << std::endl;
  server.reset();
  return {};
}
}

int zero::run_serve_cli(int argc, char** argv) {
  if (argc == 2 && (std::string_view(argv[1]) == "--help" || std::string_view(argv[1]) == "-h")) {
    std::cout << usage << penalty_help;
    return 0;
  }
  zero::CliArguments arguments(argc, argv);
  const auto options = parse(argc, arguments.argv());
  if (!options) {
    std::cerr << "zero serve: " << options.error().message << '\n';
    return 2;
  }
  const auto status = run(*options);
  if (!status) {
    std::cerr << "zero serve: " << status.error().message << '\n';
    return 1;
  }
  return 0;
}

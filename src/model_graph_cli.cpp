#include "model_cli.hpp"
#include "model_runner.hpp"
#include "model_weights.hpp"
#include "model_graph_options.hpp"
#include "loading_progress.hpp"
#include "terminal.hpp"
#include <algorithm>
#include <filesystem>
#include <fstream>
#include <iostream>

namespace zero {
namespace {
Result<int> run_impl(int argc, char** argv) {
  ZERO_ASSIGN(options,parse_model_graph_options(argc,argv));
  LoadingBar loading(std::cerr, is_terminal(stderr));
  const auto& model = options.model; const auto& destination = options.destination;
  namespace fs = std::filesystem;
  std::error_code error;
  const auto model_path = fs::weakly_canonical(model, error);
  if (error) return failure("cannot resolve model path: " + error.message(), ErrorCode::io);
  const auto destination_path = fs::weakly_canonical(destination, error);
  if (error) return failure("cannot resolve Mermaid destination: " + error.message(), ErrorCode::io);
  if (model_path == destination_path)
    return failure("Mermaid destination must differ from the model file");
  const auto render = [&]() -> Result<std::string> {
    if (options.mode == "startup") return capture_startup_mermaid(options);
    if (!options.mode.empty()) return capture_mermaid(options);
    ZERO_ASSIGN(file, GgufFile::open(model));
    ZERO_ASSIGN(config, ModelConfig::create(file));
    // Static export creates pipelines and records commands without inference.
    ZERO_ASSIGN(runner, ModelRunner::create(file, std::min(config.context,config.window), ModelRunner::Speculation::disabled,
                       INKLING_PREFILL_BATCH, ModelRunner::DraftRouting::top_two,config.vocab));
    return runner.mermaid(&options.analytics);
  };
  ZERO_ASSIGN(graph,render());
  const fs::path path(destination);
  if (!path.parent_path().empty()) {
    fs::create_directories(path.parent_path(), error);
    if (error) return failure("cannot create Mermaid directory: " + error.message(), ErrorCode::io);
  }
  std::ofstream output(path);
  if (!output || !(output << graph).flush()) return failure("cannot write Mermaid file: " + destination, ErrorCode::io);
  if (!(std::cout << graph)) return failure("cannot print Mermaid graph", ErrorCode::io);
  std::cerr << "Mermaid saved to " << destination << '\n';
  if (!std::cerr) return failure("cannot print Mermaid destination", ErrorCode::io);
  return 0;
}
}
int run_model_graph_cli(int argc, char** argv) {
  const auto result = run_impl(argc, argv);
  if (result) return *result;
  std::cerr << "model graph CLI: " << result.error().message << '\n';
  return 1;
}
}

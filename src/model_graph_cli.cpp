#include "model_cli.hpp"
#include "model_runner.hpp"
#include "model_weights.hpp"
#include <algorithm>
#include <filesystem>
#include <fstream>
#include <iostream>

namespace zero {
namespace {
Result<int> run_impl(int argc, char** argv) {
  std::string model, destination;
  for (int i = 1; i < argc; ++i) {
    const std::string_view arg = argv[i];
    if ((arg != "--gguf" && arg != "--dump-mermaid") || i+1 == argc)
      return failure("usage: megakernel_bench --gguf FILE --dump-mermaid PATH.mmd");
    auto& target = arg == "--gguf" ? model : destination;
    if (!target.empty()) return failure("duplicate " + std::string(arg));
    target = argv[++i];
    if (target.empty() || target.starts_with("--")) return failure("missing value for " + std::string(arg));
  }
  if (model.empty() || destination.empty())
    return failure("--dump-mermaid requires --gguf FILE and an output path");
  namespace fs = std::filesystem;
  std::error_code error;
  const auto model_path = fs::weakly_canonical(model, error);
  if (error) return failure("cannot resolve model path: " + error.message(), ErrorCode::io);
  const auto destination_path = fs::weakly_canonical(destination, error);
  if (error) return failure("cannot resolve Mermaid destination: " + error.message(), ErrorCode::io);
  if (model_path == destination_path)
    return failure("Mermaid destination must differ from the model file");
  ZERO_ASSIGN(file, GgufFile::open(model));
  ZERO_ASSIGN(config, ModelConfig::create(file));
  // Record the ordinary decode graph at one sliding-window context capacity.
  // Pipeline creation provides ANV statistics; graph export submits no GPU work.
  ZERO_ASSIGN(runner, ModelRunner::create(file, std::min(config.context,config.window), ModelRunner::Speculation::disabled,
                     INKLING_PREFILL_BATCH, ModelRunner::DraftRouting::top_two,config.vocab));
  ZERO_ASSIGN(graph, runner.mermaid());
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

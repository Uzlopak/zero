#include "model_cli.hpp"
#include "model_runner.hpp"
#include "model_weights.hpp"
#include <algorithm>
#include <filesystem>
#include <fstream>
#include <iostream>
#include <stdexcept>

namespace zero {
int run_model_graph_cli(int argc, char** argv) {
  std::string model, destination;
  for (int i = 1; i < argc; ++i) {
    const std::string_view arg = argv[i];
    if ((arg != "--gguf" && arg != "--dump-mermaid") || i+1 == argc)
      throw std::invalid_argument("usage: megakernel_bench --gguf FILE --dump-mermaid PATH.mmd");
    auto& target = arg == "--gguf" ? model : destination;
    if (!target.empty()) throw std::invalid_argument("duplicate " + std::string(arg));
    target = argv[++i];
    if (target.empty() || target.starts_with("--")) throw std::invalid_argument("missing value for " + std::string(arg));
  }
  if (model.empty() || destination.empty())
    throw std::invalid_argument("--dump-mermaid requires --gguf FILE and an output path");
  namespace fs = std::filesystem;
  if (fs::weakly_canonical(model) == fs::weakly_canonical(destination))
    throw std::invalid_argument("Mermaid destination must differ from the model file");
  const auto file = GgufFile::open(model);
  const ModelConfig config(file);
  // Record the ordinary decode graph at one sliding-window context capacity.
  // Pipeline creation provides ANV statistics; graph export submits no GPU work.
  ModelRunner runner(file, std::min(config.context,config.window), ModelRunner::Speculation::disabled,
                     INKLING_PREFILL_BATCH, ModelRunner::DraftRouting::top_two,config.vocab);
  const auto graph = runner.mermaid();
  const fs::path path(destination);
  if (!path.parent_path().empty()) fs::create_directories(path.parent_path());
  std::ofstream output(path);
  if (!output || !(output << graph).flush()) throw std::runtime_error("cannot write Mermaid file: " + destination);
  std::cout << graph;
  std::cerr << "Mermaid saved to " << destination << '\n';
  return 0;
}
}

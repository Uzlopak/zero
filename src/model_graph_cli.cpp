#include "model_cli.hpp"
#include "model_runner.hpp"
#include "model_weights.hpp"
#include "model_graph_options.hpp"
#include "loading_progress.hpp"
#include "terminal.hpp"
#include <algorithm>
#include <filesystem>
#include <cstdio>
#include <fcntl.h>
#include <sys/stat.h>
#include <unistd.h>
#include <iostream>

namespace zero {
namespace {
Status write_graph(const std::filesystem::path& path, const std::string& model, std::string_view graph) {
  // Check the opened output inode before truncating it, including hard links
  // created while the graph was being captured.
  const int fd = open(path.c_str(), O_WRONLY | O_CREAT | O_CLOEXEC, 0666);
  if (fd < 0) return failure("cannot open Mermaid file: " + path.string(), ErrorCode::io);
  struct stat source{}, target{};
  if (stat(model.c_str(), &source) || fstat(fd, &target)) {
    close(fd);
    return failure("cannot check Mermaid file identity", ErrorCode::io);
  }
  if (source.st_dev == target.st_dev && source.st_ino == target.st_ino) {
    close(fd);
    return failure("Mermaid destination must differ from the model file");
  }
  auto* output = fdopen(fd, "w");
  if (!output) {
    close(fd);
    return failure("cannot open Mermaid output stream", ErrorCode::io);
  }
  const bool written = (!S_ISREG(target.st_mode) || ftruncate(fd, 0) == 0) &&
                       std::fwrite(graph.data(), 1, graph.size(), output) == graph.size();
  if (std::fclose(output) || !written) return failure("cannot write Mermaid file: " + path.string(), ErrorCode::io);
  return {};
}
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
  const bool same_inode = fs::equivalent(model_path, destination_path, error);
  if (error && error != std::errc::no_such_file_or_directory)
    return failure("cannot compare Mermaid destination: " + error.message(), ErrorCode::io);
  if (model_path == destination_path || same_inode)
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
  ZERO_CHECK(write_graph(path, model, graph));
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

// The `zero` binary: one front end with llama.cpp-style subcommands. Models run on Level Zero.
#include "cli/cli.hpp"
#include "cli/asr.hpp"
#include "cli/connect.hpp"
#include "cli/launch.hpp"
#include "core/terminal.hpp"
#include "cli/download.hpp"
#include "cli/image.hpp"
#include "cli/preset.hpp"
#include "cli/split_experts.hpp"
#include "format/gguf.hpp"
#include "bench/bench.hpp"
#include "cli/run.hpp"
#include "serve/cli.hpp"

#include <iostream>
#include <string>
#include <string_view>

namespace {
// `--prompt` and `--conversation` pick the model's front end; without either a Qwen model opens the chat.
zero::Result<int> run_model_command(int argc, char** argv) {
  const std::string_view mode = argc > 1 ? argv[1] : "";
  if (mode=="download") {
    const std::vector<std::string_view> args(argv+2,argv+argc);
    return zero::run_download(args);
  }
  if (mode == "split-experts") return zero::run_split_experts(argc, argv);
  if (mode == "--inspect-model") {
    if (argc != 4 || std::string_view(argv[2]) != "--model") return zero::failure("usage: zero --inspect-model --model FILE");
    ZERO_CHECK(zero::inspect_gguf(argv[3], true));
    return 0;
  }
  return zero::run_cli(argc, argv);
}
}

static int dispatch(int argc, char** argv) {
  // `bench` keeps llama-bench's meanings of -p and -n, so it parses the arguments untranslated.
  const std::string_view command = argc > 1 ? argv[1] : "";
  if (command == "asr") {
    const std::vector<std::string_view> args(argv + 2, argv + argc);
    auto result = zero::cli::run_asr(args);
    if (result) return *result;
    std::cerr << "zero asr: " << result.error().message << '\n';
    return 1;
  }
  if (command == "image") {
    const std::vector<std::string_view> args(argv + 2, argv + argc);
    auto result = zero::cli::run_image(args);
    if (result) return *result;
    std::cerr << "zero image: " << result.error().message << '\n';
    return 1;
  }
  if (command == "bench") return zero::run_inference_bench_cli(argc - 1, argv + 1);
  if (command == "connect") {
    const std::vector<std::string_view> args(argv + 2, argv + argc);
    auto result = zero::run_connect(args);
    if (result) return *result;
    std::cerr << "zero connect: " << result.error().message << '\n';
    return 2;
  }
  if (command == "help" || command == "--help" || command == "-h") {
    std::cout << zero::cli_help();
    return 0;
  }
  // Bare `zero` on a terminal is the menu for the server's settings.
  if (command.empty() || command == "--model-dir" || command == "--dflash2-dir") {
    if (!zero::is_terminal(stdin) || !zero::is_terminal(stdout)) {
      std::cerr << zero::cli_help();
      return 1;
    }
    auto result = zero::run_launch({argv + 1, argv + argc}, argv[0]);
    if (result) return *result;
    std::cerr << "zero: " << result.error().message << '\n';
    return 2;
  }
  // `serve` translates its own arguments.
  if (command == "serve") return zero::run_serve_cli(argc - 1, argv + 1, argv[0]);
  zero::CliArguments arguments(argc, argv);
  const auto result = run_model_command(argc, arguments.argv());
  if (result) return *result;
  std::cerr << "zero: " << result.error().message << '\n';
  return 1;
}

int main(int argc,char** argv) {
  auto args=zero::expand_preset({argv,size_t(argc)});
  if (!args) { std::cerr<<"zero: "<<args.error().message<<'\n';return 1; }
  std::vector<char*> expanded;
  for (auto& arg:*args) expanded.push_back(arg.data());
  expanded.push_back(nullptr);
  return dispatch(int(args->size()),expanded.data());
}

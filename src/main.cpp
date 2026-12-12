// The `zero` binary: one front end with llama.cpp-style subcommands. Models run on Level Zero.
#include "cli/cli.hpp"
#include "format/gguf.hpp"
#include "bench/inference_bench.hpp"
#include "qwen4/cli/qwen4_cli.hpp"
#include "serve/serve_cli.hpp"

#include <iostream>
#include <string>
#include <string_view>

namespace {
// `--prompt` and `--conversation` pick the model's front end; without either a Qwen model opens the chat.
zero::Result<int> run_model_command(int argc, char** argv) {
  const std::string_view mode = argc > 1 ? argv[1] : "";
  if (mode == "--inspect-model") {
    if (argc != 4 || std::string_view(argv[2]) != "--model") return zero::failure("usage: zero --inspect-model --model FILE");
    ZERO_CHECK(zero::inspect_gguf(argv[3], true));
    return 0;
  }
  if (zero::is_qwen4_command(argc, argv)) return zero::run_qwen4_cli(argc, argv);
  return zero::failure("pass --model FILE of a Qwen4 model; see zero help", zero::ErrorCode::invalid_argument);
}
}

int main(int argc, char** argv) {
  // `bench` keeps llama-bench's meanings of -p and -n, so it parses the arguments untranslated.
  const std::string_view command = argc > 1 ? argv[1] : "";
  if (command == "bench") return zero::run_inference_bench_cli(argc - 1, argv + 1);
  if (command == "help" || command == "--help" || command == "-h") {
    std::cout << zero::cli_help();
    return 0;
  }
  if (command.empty()) {
    std::cerr << zero::cli_help();
    return 1;
  }
  zero::CliArguments arguments(argc, argv);
  if (command == "serve") return zero::run_serve_cli(argc - 1, arguments.argv() + 1);
  const auto result = run_model_command(argc, arguments.argv());
  if (result) return *result;
  std::cerr << "zero: " << result.error().message << '\n';
  return 1;
}

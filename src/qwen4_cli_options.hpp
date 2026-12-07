#pragma once
// Options of `zero` on Qwen4: the Qwen3.5 ones that apply to a CPU run, and --ple.
#include "qwen35_cli_options.hpp"

namespace zero {
struct Qwen4CliOptions {
  std::string engram;
  Qwen35CliOptions common;
};
[[nodiscard]] Result<Qwen4CliOptions> parse_qwen4_cli(int argc, const char* const* argv);
}

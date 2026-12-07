#pragma once
// Options of `zero` on Qwen4: the Qwen3.5 ones that apply, --ple, and --draft (greedy only: the MTP block
// drafts one token and the trunk checks it with its own greedy pick).
#include "qwen35_cli_options.hpp"

namespace zero {
struct Qwen4CliOptions {
  std::string engram;
  bool draft=false;
  Qwen35CliOptions common;
};
[[nodiscard]] Result<Qwen4CliOptions> parse_qwen4_cli(int argc, const char* const* argv);
}

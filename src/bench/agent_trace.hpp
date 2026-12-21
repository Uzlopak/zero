#pragma once
#include "core/status.hpp"
#include <vector>

namespace zero::agent {
// Inputs are complete requests. History links never splice generated output into a replay.
struct Turn {
  std::string session, messages, tool;
  std::string tools;  // the request's minified tools array, empty for none
  std::vector<uint32_t> tokens;
  std::optional<size_t> parent,after;
  uint64_t seed=0;
  uint32_t arrival_ms=0,delay_ms=0,limit=0,cancel_after=0;
  double temperature=0;
  bool reject=false;
};
using Trace=std::vector<Turn>;
[[nodiscard]] Result<Trace> parse_trace(std::string_view);
[[nodiscard]] Result<std::string> fixture(std::string_view name,uint32_t prefix,uint32_t branches);
[[nodiscard]] Result<std::string> read_trace(const std::string& path);
}

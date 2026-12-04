#pragma once
#include "status.hpp"
#include <span>

namespace zero {
struct MtpGraphOptions {
  std::string model,draft,prompt,output;
  uint32_t samples=2;
};
[[nodiscard]] inline Result<MtpGraphOptions> parse_mtp_graph_options(std::span<const std::string_view> args) {
  if (args.size()!=4 && args.size()!=5)
    return failure("usage: mtp_graph_capture MODEL MTP PROMPT_FILE OUTPUT_DIRECTORY [SAMPLES]");
  for (const auto arg:args) if (arg.empty()) return failure("capture arguments must not be empty");
  MtpGraphOptions out{std::string(args[0]),std::string(args[1]),std::string(args[2]),std::string(args[3])};
  if (args.size()==5) {
    ZERO_ASSIGN(samples,parse_number<uint32_t>(args[4],"SAMPLES"));out.samples=samples;
    if (samples<2 || samples>16) return failure("capture SAMPLES must be 2..16");
  }
  return out;
}
[[nodiscard]] inline Result<uint32_t> mtp_graph_capacity(uint32_t active) {
  if (!active || active>8) return failure("MTP target active rows must be 1..8");
  return active==1?1u:active<=4?4u:8u;
}
}

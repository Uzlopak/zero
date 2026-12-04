#pragma once
#include "status.hpp"
#include <span>

namespace zero {
struct MtpGraphOptions {
  std::string model,draft,prompt,output;
  uint32_t samples=2;
  uint32_t rows=0;
  bool cache_counters=true;
  bool counter_queue=false;
};
[[nodiscard]] inline Result<MtpGraphOptions> parse_mtp_graph_options(std::span<const std::string_view> args) {
  if (args.size()<4)
    return failure("usage: mtp_graph_capture MODEL MTP PROMPT_FILE OUTPUT_DIRECTORY [SAMPLES] [--rows 1|2|4|8] [--no-cache-counters]");
  for (const auto arg:args) if (arg.empty()) return failure("capture arguments must not be empty");
  MtpGraphOptions out{std::string(args[0]),std::string(args[1]),std::string(args[2]),std::string(args[3])};
  bool has_samples=false;
  for (size_t i=4;i<args.size();++i) {
    if (args[i]=="--rows") {
      if (out.rows || ++i==args.size()) return failure("capture --rows needs one active-row count");
      ZERO_ASSIGN(rows,parse_number<uint32_t>(args[i],"active rows"));
      if (rows!=1 && rows!=2 && rows!=4 && rows!=8) return failure("capture --rows must be 1, 2, 4 or 8");
      out.rows=rows;
    } else if (args[i]=="--no-cache-counters") {
      if (!out.cache_counters) return failure("duplicate --no-cache-counters");
      out.cache_counters=false;
    } else if (args[i]=="--counter-queue") {
      out.counter_queue=true;
    } else {
      if (has_samples) return failure("unexpected capture argument");
      ZERO_ASSIGN(samples,parse_number<uint32_t>(args[i],"SAMPLES"));out.samples=samples;
      if (samples<2 || samples>16) return failure("capture SAMPLES must be 2..16");
      has_samples=true;
    }
  }
  if (out.counter_queue && out.cache_counters) return failure("--counter-queue requires --no-cache-counters");
  return out;
}
// The collector owns one START/END window. A replay therefore measures one
// explicit target variant once, without simultaneous Vulkan performance queries.
[[nodiscard]] inline Result<MtpGraphOptions> effective_mtp_capture_options(MtpGraphOptions options,bool oa) {
  if (oa) {
    if (options.cache_counters || !options.rows) return failure("OA replay requires one --rows variant and --no-cache-counters");
    options.samples=1;
  }
  return options;
}
[[nodiscard]] inline Result<uint32_t> mtp_graph_capacity(uint32_t active) {
  if (!active || active>8) return failure("MTP target active rows must be 1..8");
  return active==1?1u:active<=4?4u:8u;
}
}

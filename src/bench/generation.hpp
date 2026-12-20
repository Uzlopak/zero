#pragma once
#include "serve/backend.hpp"

#include <iosfwd>
#include <map>
#include <optional>
#include <span>
#include <string>
#include <string_view>
#include <vector>

namespace zero {
[[nodiscard]] Result<int> run_generation_bench(std::span<const std::string_view> args);

namespace generation {
struct File { std::string path; bool request; };
struct Options {
  std::string model,ple,drafter,depth_file,kv="f32";
  std::vector<std::string> modes,expert_flags;
  std::vector<File> files;
  std::vector<uint32_t> parallel{1},depths{0},widths;
  std::map<uint32_t,std::vector<double>> synthetic;
  serve::SamplingParams sampling{0,0.9,0,128};
  uint32_t context=8192,repetitions=3,ngram=6,warmups=0;
  bool json=false,help=false;
};
struct Config { std::string mode; uint32_t parallel,width; };
struct Prepared {
  serve::ApiRequest request;
  ChatRequest chat;
  std::vector<uint32_t> prompt;
  bool synthetic=false;
};
struct Row {
  serve::Generation stats;
  std::vector<int32_t> tokens;
  size_t calls=0;
};
struct Sample {
  double seconds=0;
  uint64_t joint_batches=0,paired_prefill_batches=0;
  std::optional<uint32_t> expert_slots;
  std::string expert_file;
  std::vector<Row> rows;
};

[[nodiscard]] Result<Options> parse_options(std::span<const std::string_view> args);
[[nodiscard]] std::vector<Config> configurations(const Options&);
[[nodiscard]] serve::BackendOptions backend_options(const Options&,const Config&);
[[nodiscard]] Result<Prepared> prepare(serve::ServeEngine&,const Options&,const File&,std::string_view body);
[[nodiscard]] Result<Sample> measure(serve::ServeEngine&,const Prepared&,std::span<const uint32_t> depth);
void report(std::ostream&,const Options&,const Config&,const File&,uint32_t depth,std::span<const Sample>);
}
}
